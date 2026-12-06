import "dart:async";
import "dart:convert";

import "package:dartx/dartx.dart";
import "package:dbus/dbus.dart";
import "package:flutter/foundation.dart";
import "package:tronco/tronco.dart";
import "package:waywing/core/config.dart";
import "package:waywing/core/service.dart";
import "package:waywing/core/service_registry.dart";
import "package:nm/nm.dart";
import "package:waywing/modules/nm/nm_config.dart";
import "package:waywing/modules/nm/service/nm_connection_settings.dart";
import "package:waywing/modules/nm/service/nm_database.dart";
import "package:waywing/util/dbus_utils.dart";
import "package:waywing/util/derived_value_notifier.dart";

class NetworkManagerService extends Service<NetworkManagerServiceConfig> {
  late final NetworkManagerClient _client;
  late final NMServiceDevices devices;
  late final NmDatabase hiddenDevices;

  NetworkManagerService._();

  static registerService(RegisterServiceCallback registerService) {
    registerService<NetworkManagerService, NetworkManagerServiceConfig>(
      ServiceRegistration(
        constructor: NetworkManagerService._,
        schemaBuilder: () => NetworkManagerServiceConfig.schema,
        configBuilder: NetworkManagerServiceConfig.fromBlock,
      ),
    );
  }

  @override
  Future<void> init() async {
    _client = NetworkManagerClient();
    await _client.connect();
    hiddenDevices = NmDatabase("${getConfigurationDirectoryPath()}/nm_hidden_devices", logger);
    devices = NMServiceDevices(_client, logger, config, hiddenDevices);
    await devices.init();
  }

  @override
  Future<void> dispose() async {
    await devices.dispose();
    await _client.close();
  }
}

class NMServiceDevices extends ChangeNotifier implements ValueListenable<List<NMServiceDevice>> {
  @override
  final List<NMServiceDevice> value = [];

  final NetworkManagerClient _client;
  final Logger _logger;
  final NetworkManagerServiceConfig _config;
  final NmDatabase hiddenDevices;

  NMServiceDevices(this._client, this._logger, this._config, this.hiddenDevices);

  late StreamSubscription _deviceAddedSubscription;
  late StreamSubscription _deviceRemovedSubscription;

  Future<void> init() async {
    for (final e in _client.devices) {
      if (_isDeviceHidden(e)) {
        _logger.trace("Ignoring device on init: ${e.deviceType} ${e.path}");
        continue;
      }
      value.add(NMServiceDevice.build(_client, e, _logger));
    }
    _deviceAddedSubscription = _client.deviceAdded.listen((e) async {
      if (_isDeviceHidden(e)) {
        _logger.trace("Ignoring device added: ${e.deviceType} ${e.path}");
        return;
      }
      _logger.debug("added device: ${e.deviceType} ${e.path}");
      final device = NMServiceDevice.build(_client, e, _logger);
      await device.init();
      value.add(device);
      notifyListeners();
    });
    _deviceRemovedSubscription = _client.deviceRemoved.listen((e) {
      _logger.debug("removed device: ${e.deviceType} ${e.path}");
      var removed = false;
      value.removeWhere((v) {
        final result = v._device == e;
        removed = removed || result;
        return result;
      });
      if (removed) {
        notifyListeners();
      }
    });
    // TODO: 2 listen to changes in hiddenDevices db file and refresh accordingly
    await Future.wait(value.map((e) => e.init()));
  }

  @override
  Future<void> dispose() async {
    super.dispose();
    for (final e in value) {
      e.dispose();
    }
    await Future.wait([
      _deviceAddedSubscription.cancel(),
      _deviceRemovedSubscription.cancel(),
    ]);
  }

  Future<void> hideDevice(NMServiceDevice device) async {
    await hiddenDevices.insert(device._device.interface); // maybe we should use .udi instead?
    var removed = false;
    value.removeWhere((v) {
      final result = isDeviceHidden(v);
      removed = removed || result;
      return result;
    });
    if (removed) {
      notifyListeners();
    }
  }

  bool isDeviceHidden(NMServiceDevice device) {
    return _isDeviceHidden(device._device);
  }

  bool _isDeviceHidden(NetworkManagerDevice device) {
    if (device.activeConnection?.id == "lo") {
      return true; // ignore loopback interface
    }
    for (final e in _config.excludedDeviceTypes) {
      if (device.deviceType.name == e) {
        return true;
      }
    }
    for (final e in hiddenDevices.getAll()) {
      if (device.interface == e) {
        return true; // maybe we should use .udi instead?
      }
    }
    return false;
  }
}

class NMServiceDevice {
  ValueListenable<NetworkManagerActiveConnection?> get activeConnection => _activeConnection;
  final DBusPropertyValueNotifier<NetworkManagerActiveConnection?> _activeConnection;

  ValueListenable<String?> get activeConnectionName => _activeConnectionName;
  late final ValueListenable<String?> _activeConnectionName;

  ValueListenable<bool> get isConnected => _isConnected;
  late final DerivedValueNotifier<bool> _isConnected;

  ValueListenable<int?> get txBytes => _txBytes;
  final DBusPropertyValueNotifier<int?> _txBytes;

  ValueListenable<int?> get rxBytes => _rxBytes;
  final DBusPropertyValueNotifier<int?> _rxBytes;

  ValueListenable<double?> get txRate => _txRate;
  late final DerivedValueNotifier<double?> _txRate;

  ValueListenable<double?> get rxRate => _rxRate;
  late final DerivedValueNotifier<double?> _rxRate;

  NetworkManagerDeviceType get deviceType => _device.deviceType;
  String get path => _device.path;

  final NetworkManagerClient _client;
  final NetworkManagerDevice _device;
  final Logger _logger;

  NMServiceDevice(this._client, this._device, this._logger)
    : _activeConnection = DBusPropertyValueNotifier(
        name: "ActiveConnection",
        stream: _device.propertiesChanged,
        callback: () => _device.activeConnection,
      ),
      // TODO: 3 can "Statistics" object change, which means we would need to re-init this (or update the stream in the notifier)
      _txBytes = DBusPropertyValueNotifier(
        name: "TxBytes",
        stream: _device.statistics?.propertiesChanged,
        callback: () => _device.statistics?.txBytes,
      ),
      _rxBytes = DBusPropertyValueNotifier(
        name: "RxBytes",
        stream: _device.statistics?.propertiesChanged,
        callback: () => _device.statistics?.rxBytes,
      );

  factory NMServiceDevice.build(NetworkManagerClient client, NetworkManagerDevice device, Logger logger) {
    if (device.deviceType == NetworkManagerDeviceType.wifi) {
      return NMServiceWifiDevice(client, device, logger);
    }
    return NMServiceDevice(client, device, logger);
  }

  int? _prevTxBytes;
  int? _prevRxBytes;

  @mustCallSuper
  Future<void> init() async {
    if (_device.statistics?.refreshRateMs == 0) {
      // TODO: 2 NM should we expose statistics refreshRateMs as an option?
      await _device.statistics!.setRefreshRateMs(1000);
    }

    _isConnected = DerivedValueNotifier(
      dependencies: [_activeConnection],
      derive: () => _activeConnection.value != null,
    );
    initActiveConnectionName();

    _txRate = DerivedValueNotifier(
      dependencies: [_txBytes],
      derive: () {
        final prevTxBytes = _prevTxBytes;
        _prevTxBytes = _txBytes.value;
        if (prevTxBytes == null) return null;
        final txBytes = _txBytes.value;
        if (txBytes == null) return null;
        final refreshRateMs = _device.statistics?.refreshRateMs;
        if (refreshRateMs == null) return null;
        return (txBytes - prevTxBytes) / (refreshRateMs / 1000);
      },
    );
    _rxRate = DerivedValueNotifier(
      dependencies: [_rxBytes],
      derive: () {
        final prevRxBytes = _prevRxBytes;
        _prevRxBytes = _rxBytes.value;
        if (prevRxBytes == null) return null;
        final rxBytes = _rxBytes.value;
        if (rxBytes == null) return null;
        final refreshRateMs = _device.statistics?.refreshRateMs;
        if (refreshRateMs == null) return null;
        return (rxBytes - prevRxBytes) / (refreshRateMs / 1000);
      },
    );
  }

  void initActiveConnectionName() {
    _activeConnectionName = DerivedValueNotifier(
      dependencies: [_activeConnection],
      derive: () => _activeConnection.value?.id,
    );
  }

  @mustCallSuper
  void dispose() {
    _txBytes.dispose();
    _rxBytes.dispose();
    _txRate.dispose();
    _rxRate.dispose();
    _activeConnection.dispose();
    _isConnected.dispose();
  }
}

extension on Iterable<NetworkManagerAccessPoint> {
  Iterable<NetworkManagerAccessPoint> removeHidden() sync* {
    for (final e in this) {
      if (e.ssid.isNotEmpty) {
        yield e;
      }
    }
  }

  Iterable<NetworkManagerAccessPoint> removeInvalidUtf8Ssid() sync* {
    for (final e in this) {
      try {
        utf8.decode(e.ssid);
        yield e;
      } catch (_) {}
    }
  }

  Iterable<NMServiceAccessPoint> deduplicate(NetworkManagerAccessPoint? currentConnection) sync* {
    final state = <_DeduplicatedElement>{};
    int index = -1;
    final list = toList();
    for (final e in list) {
      index++;

      final element = _DeduplicatedElement(e.ssid, index);

      // if (e.hwAddress == currentConnection?.hwAddress) {
      //   state.add(element);
      //   continue;
      // }

      if (!state.contains(element)) {
        state.add(element);
        element.accessPoint = NMServiceAccessPoint(e, false)..init();
        yield element.accessPoint!;
      } else {
        state.lookup(element)!.accessPoint!.isDuplicated = true;
        yield NMServiceAccessPoint(e, true)..init();
      }
      // final prev = list[state.lookup(element)!.index];
      // if (prev.hwAddress == currentConnection?.hwAddress) {
      //   continue;
      // }

      // final prevRank = _rankAccessPoint(prev);
      // final newRank = _rankAccessPoint(e);
      // if (newRank > prevRank) {
      //   state.add(element);
      // }
    }
  }
}

class _DeduplicatedElement {
  List<int> ssid;
  int index;
  NMServiceAccessPoint? accessPoint;
  _DeduplicatedElement(this.ssid, this.index);

  @override
  bool operator ==(covariant _DeduplicatedElement other) {
    if (identical(ssid, other.ssid)) {
      return true;
    }
    if (ssid.length != other.ssid.length) {
      return false;
    }
    for (int i = 0; i < ssid.length; i++) {
      if (ssid[i] != other.ssid[i]) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(ssid);
}

class NMServiceWifiDevice extends NMServiceDevice {
  ValueListenable<List<NMServiceAccessPoint>> get accessPoints => _accessPoints;
  final DBusPropertyValueNotifier<List<NMServiceAccessPoint>> _accessPoints;

  ValueListenable<NMServiceAccessPoint?> get activeAccessPoint => _activeAccessPoint;
  final DBusPropertyValueNotifier<NMServiceAccessPoint?> _activeAccessPoint;

  ValueListenable<int> get lastScan => _lastScan;
  final DBusPropertyValueNotifier<int> _lastScan;

  ValueListenable<bool> get wirelessEnabled => _wirelessEnabled;
  final DBusPropertyValueNotifier<bool> _wirelessEnabled;

  NMServiceWifiDevice(super._client, super._device, super._logger)
    : _activeAccessPoint = DBusPropertyValueNotifier(
        name: "ActiveAccessPoint",
        stream: _device.wireless!.propertiesChanged,
        callback: () {
          if (_device.wireless!.activeAccessPoint == null) return null;
          final result = NMServiceAccessPoint(_device.wireless!.activeAccessPoint!, true);
          result.init();
          return result;
        },
      ),
      // TODO: 3 is probably that there is a leak here because the previous NMServiceAccessPoint
      // did not dispose when changed (same in _activeAccessPoint)
      _accessPoints = DBusPropertyValueNotifier(
        name: "AccessPoints",
        stream: _device.wireless!.propertiesChanged,
        callback: () => _device.wireless!.accessPoints
            .removeHidden()
            .removeInvalidUtf8Ssid()
            .deduplicate(_device.wireless!.activeAccessPoint)
            .sortedByDescending((e) => e._accessPoint.strength)
            .toList(),
      ),
      _lastScan = DBusPropertyValueNotifier(
        name: "LastScan",
        stream: _device.wireless!.propertiesChanged,
        callback: () => _device.wireless!.lastScan,
      ),
      _wirelessEnabled = DBusPropertyValueNotifier(
        name: "WirelessEnabled",
        stream: _client.propertiesChanged,
        callback: () => _client.wirelessEnabled,
      );

  @override
  Future<void> init() async {
    await super.init();
  }

  @override
  void initActiveConnectionName() {
    _activeConnectionName = DerivedValueNotifier(
      dependencies: [_activeConnection, _activeAccessPoint],
      derive: () {
        if (_activeConnection.value == null) return null;
        return _activeAccessPoint.value?.ssid ?? _activeConnection.value!.id;
      },
    );
  }

  @override
  void dispose() {
    _activeAccessPoint.dispose();
    _accessPoints.dispose();
    _lastScan.dispose();
    _wirelessEnabled.dispose();
    super.dispose();
  }

  Future<void> requestScan() async {
    await _device.wireless!.requestScan();
  }

  Future<void> awaitScan() async {
    final completer = Completer();
    listener() => completer.complete();
    lastScan.addListener(listener);
    await completer.future;
    lastScan.removeListener(listener);
  }

  Future<void> setWirelessEnabled(bool enabled) async {
    await _client.setWirelessEnabled(enabled);
  }

  Future<void> disconnect() async {
    _logger.trace("Disconnecting device: ${_device.interface}");
    await _device.disconnect();
  }

  Future<ConnectResponse> _activateConnection(
    NetworkManagerSettingsConnection conn,
    Map<String, Map<String, DBusValue>> settings,
    NMServiceAccessPoint ap,
    String? userPassword,
  ) async {
    _logger.debug(
      "Activating connection: inferface: ${_device.interface} ssid: ${utf8.decode(ap._accessPoint.ssid)}",
    );

    if (ap._accessPoint.rsnFlags.isNotEmpty) {
      final password = userPassword ?? await _getSavedWifiPsk(_device, ap._accessPoint, conn, settings);
      if (password == null) {
        return ConnectResponse.needsPassword;
      }
      if (userPassword != null) {
        // if a user password was provided, update connection settings
        final securityField = _getSecurityField(settings);
        if (settings[securityField] == null) {
          throw StateError("Settings does not has a security field:\n$settings");
        }
        _logger.trace("Updating connection settings\n$settings");
        settings[securityField]!["psk"] = DBusString(password);
        _logger.trace("New connection settings\n$settings");
        await _updateConnectionAndWait(conn, settings);
        _logger.trace("Connection settings after update\n${await conn.getSettings()}");
      }
    }
    try {
      await conn.update(settings);
      await _client.activateConnection(device: _device, accessPoint: ap._accessPoint, connection: conn);
    } catch (e, st) {
      if (e.toString() == "Null check operator used on a null value") {
        _logger.warning(
          "It seems there is a bug on the nm "
          "library, it throws a null check operator error and "
          "ignoring the error seems to be safe",
          error: e,
          stackTrace: st,
        );
      } else {
        _logger.error("client.activateConnection", error: e, stackTrace: st);
        return ConnectResponse.unknownError;
      }
    }
    return ConnectResponse.success;
  }

  Future<ConnectResponse> _createConnection(
    NMServiceAccessPoint ap,
    String? userPassword,
    bool? autoconnect,
    String? band,
  ) async {
    assert(ap._accessPoint.rsnFlags.isEmpty || userPassword != null);
    _logger.trace(
      "Creating and activating connection: ${_device.interface} ${utf8.decode(ap._accessPoint.ssid)}",
    );
    final settings = createSettings(ap._accessPoint, _device, password: userPassword, autoconnect: autoconnect);
    _logger.trace("New connection: $settings");
    await _client.addAndActivateConnection(
      device: _device,
      accessPoint: ap._accessPoint,
      connection: settings,
    );
    return ConnectResponse.success;
  }

  Future<ConnectResponse> connect(
    NMServiceAccessPoint ap, {
    bool? autoconnect,
    String? userPassword,
    String? band,
  }) async {
    final connAndSettings = await _searchForConnection(_device, ap._accessPoint);
    if (connAndSettings != null) {
      final settings = connAndSettings.$2;
      // print("WIFI BAND 1: ${settings["802-11-wireless"]?["band"]}");
      if (band != null) {
        settings["802-11-wireless"]?["band"] = DBusString(band);
      }
      // print("WIFI BAND 2: ${settings["802-11-wireless"]?["band"]} -> $band");
      // activate exisiting connection
      return _activateConnection(connAndSettings.$1, connAndSettings.$2, ap, userPassword);
    } else {
      // creating and activate a new connection
      if (ap._accessPoint.rsnFlags.isNotEmpty && userPassword == null) {
        _logger.trace(
          "Connection is protected but no password was recieved ${_device.interface} ${utf8.decode(ap._accessPoint.ssid)}",
        );
        return ConnectResponse.needsPassword;
      }
      return _createConnection(ap, userPassword, autoconnect, band);
    }
  }

  Future<void> _updateConnectionAndWait(
    NetworkManagerSettingsConnection conn,
    Map<String, Map<String, DBusValue>> settings,
  ) async {
    await conn.update(settings);
  }

  String _getSecurityField(Map<String, Map<String, DBusValue>> settings) {
    final type = settings["connection"]?["type"];
    if (type == null) {
      throw StateError("Connection settings does not have a connection type: $settings");
    }
    final securityName = "${type.asString()}-security";
    return securityName;
  }

  Future<String?> _getSavedWifiPsk(
    NetworkManagerDevice device,
    NetworkManagerAccessPoint accessPoint,
    NetworkManagerSettingsConnection connSettings,
    Map<String, Map<String, DBusValue>> settings,
  ) async {
    final securityName = _getSecurityField(settings);
    Map<String, Map<String, DBusValue>> secrets;
    try {
      secrets = await connSettings.getSecrets(securityName);
    } on DBusMethodResponseException catch (e) {
      _logger.debug("connSettings.getSecrets exception throw, assuming no secrets\n$e");
      return null;
    }
    if (secrets.isNotEmpty) {
      final security = secrets[securityName];
      if (security != null) {
        final psk = security["psk"]; // TODO: 2 could this be other value???
        if (psk != null) {
          return psk.toNative();
        }
      }
    }
    return null;
  }

  Future<(NetworkManagerSettingsConnection, Map<String, Map<String, DBusValue>>)?> _searchForConnection(
    NetworkManagerDevice device,
    NetworkManagerAccessPoint ap,
  ) async {
    final interface = DBusString(device.interface);
    final ssid = utf8.decode(ap.ssid);
    for (final conn in _client.settings.connections) {
      final settings = await conn.getSettings();
      final connSettings = settings["connection"];
      if (connSettings == null) {
        continue;
      }
      if (connSettings["id"]?.asString().startsWith("waywing-") != true) {
        // reject all connection not created by this project
        // TODO: 3 support connections created by other apps; needs reproducible examples (see #32)
        _logger.trace("Connection rejected because was not created in this application. File: ${conn.filename}");
        continue;
      }
      if (connSettings["id"]?.asString() != "waywing-$ssid" || connSettings["interface-name"] != interface) {
        _logger.trace(
          "Connection rejected because ssid and intreface did not match. "
          "File: ${conn.filename} id: ${connSettings["id"]?.asString()} != waywing-$ssid "
          "${connSettings["interface-name"]} != interface",
        );
        continue;
      }
      _logger.trace("Connection accepted. File: ${conn.filename}");
      return (conn, settings);
    }
    return null;
  }
}

class NMServiceAccessPoint {
  int? _id;
  int get id {
    _id ??= "$ssid${_accessPoint.hwAddress}${_accessPoint.frequency}".hashCode;
    return _id!;
  }

  bool isDuplicated;

  ValueListenable<double> get strength => _strength;
  final DBusPropertyValueNotifier<double> _strength;

  late final String ssid = utf8.decode(_accessPoint.ssid);

  List<NetworkManagerWifiAccessPointSecurityFlag> get rsnFlags => _accessPoint.rsnFlags;

  List<NetworkManagerWifiAccessPointSecurityFlag> get wpaFlags => _accessPoint.wpaFlags;

  late final isSecured = rsnFlags.isNotEmpty || wpaFlags.isNotEmpty;

  late final frequency = _accessPoint.frequency;

  final NetworkManagerAccessPoint _accessPoint;
  NMServiceAccessPoint(this._accessPoint, this.isDuplicated)
    : _strength = DBusPropertyValueNotifier(
        name: "Strength",
        stream: _accessPoint.propertiesChanged,
        callback: () => _accessPoint.strength / 100,
      );

  void init() {}

  void dispose() {
    _strength.dispose();
  }

  @override
  int get hashCode => ssid.hashCode;

  @override
  bool operator ==(Object other) {
    if (other is NMServiceAccessPoint) other.ssid == ssid;
    return super == other;
  }
}

enum ConnectResponse {
  needsPassword,
  success,
  unknownError,
}
