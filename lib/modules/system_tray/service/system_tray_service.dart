import "package:dbus/dbus.dart";
import "package:flutter/foundation.dart";
import "package:waywing/core/service.dart";
import "package:waywing/core/service_registry.dart";
import "package:waywing/modules/system_tray/service/spec/status_notifier_host.dart";
import "package:waywing/modules/system_tray/service/spec/status_notifier_watcher.dart";
import "package:waywing/modules/system_tray/service/status_item.dart";
import "package:waywing/services/app_identity/app_identity_service.dart";

class SystemTrayItem {
  String id;
  String name;
  String status;
  String? iconId;
  String? category;

  String? menuPath;

  SystemTrayItem({
    required this.id,
    required this.name,
    required this.status,
    this.iconId,
    this.category,
    this.menuPath,
  });
}

class SystemTrayService extends Service {
  SystemTrayService._();

  static registerService(RegisterServiceCallback registerService) {
    registerService<SystemTrayService, dynamic>(
      ServiceRegistration(
        constructor: SystemTrayService._,
      ),
    );
  }

  late DBusClient _client;
  OrgKdeStatusNotifierWatcherImpl? _watcher;
  late OrgKdeStatusNotifierHostImpl _host;
  late StatusNotifierItemsValues values;
  late AppIdentityService _appIdentity;

  @override
  Future<void> init() async {
    _appIdentity = await serviceRegistry.requestService<AppIdentityService>(this);
    _client = DBusClient.session();

    _watcher = OrgKdeStatusNotifierWatcherImpl(logger, path: OrgKdeStatusNotifierWatcherImpl.objectPath);
    await _client.registerObject(_watcher!);
    final reply = await _client.requestName(
      OrgKdeStatusNotifierWatcherImpl.interfaceName,
      flags: {DBusRequestNameFlag.doNotQueue},
    );
    final ownsWatcher = reply == DBusRequestNameReply.primaryOwner || reply == DBusRequestNameReply.alreadyOwner;
    if (!ownsWatcher) {
      // Some other process provides the watcher: run as a host of that one
      // instead of pretending to be the watcher ourselves.
      logger.warning(
        "${OrgKdeStatusNotifierWatcherImpl.interfaceName} is provided by another process ($reply), running as a host only",
      );
      await _client.unregisterObject(_watcher!);
      _watcher!.dispose();
      _watcher = null;
    }

    await _client.requestName("shell.waywing.StatusNotifierHost", flags: {DBusRequestNameFlag.doNotQueue});
    try {
      _host = OrgKdeStatusNotifierHostImpl(logger, DBusObjectPath("/"), _appIdentity);
    } catch (e, st) {
      logger.fatal('DBusObjectPath("shell.waywing.StatusNotifierHost") failed', error: e, stackTrace: st);
      rethrow;
    }
    await _client.registerObject(_host);
    try {
      await _host.init();
    } catch (e, st) {
      logger.fatal("Host initialization failed", error: e, stackTrace: st);
      rethrow;
    }

    if (ownsWatcher) {
      // Only now that the host is listening: clients woken by this signal
      // register into a host that can actually receive them.
      await _watcher!.emitStatusNotifierHostRegistered();
    } else {
      // Let the foreign watcher tell clients that a host exists.
      try {
        await _host.registerAsHost("shell.waywing.StatusNotifierHost");
      } catch (e, st) {
        logger.warning("failed to register as a status notifier host", error: e, stackTrace: st);
      }
    }

    values = StatusNotifierItemsValues(_host);
  }

  @override
  Future<void> dispose() async {
    if (_watcher != null) {
      await _client.unregisterObject(_watcher!);
      await _client.releaseName(OrgKdeStatusNotifierWatcherImpl.interfaceName);
      _watcher!.dispose();
    }
    await _client.unregisterObject(_host);
    _host.dispose();

    await _client.close();
    await serviceRegistry.releaseService(this, AppIdentityService);
    await logger.destroy();
  }
}

class StatusNotifierItemsValues {
  final OrgKdeStatusNotifierHostImpl host;

  StatusNotifierItemsValues(this.host);

  ValueListenable<List<OrgKdeStatusNotifierItemValues>> get items => host.items;
}
