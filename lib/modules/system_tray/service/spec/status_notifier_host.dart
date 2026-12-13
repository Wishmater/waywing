import "dart:async";

import "package:dbus/dbus.dart";
import "package:tronco/tronco.dart";
import "package:waywing/modules/system_tray/service/spec/istatus_notifier_item.dart";
import "package:waywing/modules/system_tray/service/spec/istatus_notifier_watcher.dart";
import "package:waywing/modules/system_tray/service/spec/status_notifier_watcher.dart";
import "package:waywing/modules/system_tray/service/status_item.dart";
import "package:waywing/util/derived_value_notifier.dart";

class OrgKdeStatusNotifierHostImpl extends DBusObject {
  late final OrgKdeStatusNotifierWatcher _watcher;
  late final _DBusUnRegistrationWatcher _dBusWatcher;

  // final Map<String, OrgKdeStatusNotifierItemValues> _items;
  ManualValueNotifier<List<OrgKdeStatusNotifierItemValues>> items;
  final Logger logger;

  final List<StreamSubscription> _subscriptions;

  /// Items currently being read, so the snapshot and the registered signal
  /// can't initialize the same item twice at the same time.
  final Set<String> _pendingAdds;

  OrgKdeStatusNotifierHostImpl(this.logger, super.path)
    : items = ManualValueNotifier([]),
      _subscriptions = [],
      _pendingAdds = {};

  /// Init all resources needed to work normally
  ///
  /// Needs to be registered first
  Future<void> init() async {
    assert(client != null);
    _watcher = OrgKdeStatusNotifierWatcher(
      client!,
      OrgKdeStatusNotifierWatcherImpl.interfaceName,
      OrgKdeStatusNotifierWatcherImpl.objectPath,
    );
    _dBusWatcher = _DBusUnRegistrationWatcher(client!);
    await _fillStatusNotifierItems();
  }

  /// Register as a status notifier host with the watcher at [service].
  ///
  /// Only used when the watcher belongs to another process: our own watcher
  /// emits the host registered signal directly.
  Future<void> registerAsHost(String service) {
    return _watcher.callRegisterStatusNotifierHost(service);
  }

  /// Init all resources needed to work normally
  ///
  /// Does not handle deregistration.
  /// Caller needs to handle that as it needs to handle registration too
  void dispose() {
    for (var e in _subscriptions) {
      e.cancel();
    }
    for (final item in items.value) {
      item.dispose();
    }
    _dBusWatcher.dispose();
    // _items.clear();
  }

  Future<void> _addItem(String itemPath) async {
    logger.debug("Host addItem $itemPath");
    final (destination, path) = OrgKdeStatusNotifierItem.splitItemStr(itemPath);

    if (items.value.indexWhere((e) => e.originalPath == itemPath) != -1) {
      logger.debug("item already in list");
      return;
    }
    if (!_pendingAdds.add(itemPath)) {
      logger.debug("item is already being added");
      return;
    }
    try {
      await _addItemValues(itemPath, destination, path);
    } finally {
      _pendingAdds.remove(itemPath);
    }
  }

  Future<void> _addItemValues(String itemPath, String destination, DBusObjectPath path) async {
    // check name owner exists
    if ((await client!.getNameOwner(destination)) == null) {
      logger.warning("no name owner for $destination");
      return;
    }

    final item = OrgKdeStatusNotifierItem(client!, destination, path);

    OrgKdeStatusNotifierItemValues itemValues;
    try {
      itemValues = OrgKdeStatusNotifierItemValues(
        item,
        logger.clone(
          properties: [
            ...logger.defaultProperties,
            StringProperty("OrgKdeStatusNotifierItemValues $itemPath")
          ],
        ),
        itemPath,
      );
    } catch (e, st) {
      logger.error("failed to initialize OrgKdeStatusNotifierItem", error: e, stackTrace: st);
      return;
    }
    try {
      await itemValues.initFields();
    } catch(e, st) {
      logger.error("initFields failed", error: e, stackTrace: st);
      return;
    }
    if (itemValues.failed) {
      logger.warning("initFields failed");
      itemValues.dispose();
      return;
    }
    // The item can leave the bus while its properties are being read.
    if ((await client!.getNameOwner(destination)) == null) {
      logger.debug("item left the bus while being added $itemPath");
      itemValues.dispose();
      return;
    }
    items.value.add(itemValues);
    _dBusWatcher.registerWatch(destination, (_, newOwner) {
      if (newOwner == null) {
        logger.debug("item got out of dbus ${itemValues.originalPath}");
        _removeItem(itemValues.originalPath);
      }
    });
    items.manualNotifyListeners();
  }

  void _removeItem(String itemPath) {
    final index = items.value.indexWhere((e) => e.originalPath == itemPath);
    if (index == -1) {
      return;
    }
    items.value.removeAt(index).dispose();
    items.manualNotifyListeners();
  }

  Future<void> _fillStatusNotifierItems() async {
    // Listen before reading the current items: a registration that arrives
    // while the snapshot is being added would otherwise be dropped by the
    // broadcast signal stream and that item would never be shown. Listening
    // also queues the AddMatch before the snapshot request on this connection,
    // so a registration can't land between the two either.
    _subscriptions.add(
      _watcher.statusNotifierItemRegistered.listen((v) async {
        try {
          await _addItem(v.arg_0);
        } catch (e, st) {
          // A failing item must not take the subscription (and the tray) down.
          logger.error("failed to add item ${v.arg_0}", error: e, stackTrace: st);
        }
      }),
    );
    _subscriptions.add(
      _watcher.statusNotifierItemUnregistered.listen((v) {
        _removeItem(v.arg_0);
      }),
    );

    List<String> itemsPath;
    try {
      itemsPath = await _watcher.getRegisteredStatusNotifierItems();
    } catch (e, st) {
      // Losing the snapshot only loses the items registered before we listened;
      // future registrations must keep working.
      logger.error("failed to get registered status notifier items", error: e, stackTrace: st);
      return;
    }
    logger.debug("_fillStatusNotifierItems $itemsPath");
    for (final itemPath in itemsPath) {
      try {
        await _addItem(itemPath);
      } catch (e, st) {
        // Keep adding the rest of the snapshot instead of failing the whole init.
        logger.error("failed to add item $itemPath", error: e, stackTrace: st);
      }
    }
  }
}

typedef _Callback = void Function(String? oldName, String? newName);
class _DBusUnRegistrationWatcher {
  final DBusClient _client;
  final Map<String, _Callback> _toWatch;
  late final StreamSubscription _subscription;

  _DBusUnRegistrationWatcher(this._client) : _toWatch = {} {
    _subscription = _client.nameOwnerChanged.listen((event) {
      _toWatch[event.name]?.call(event.oldOwner, event.newOwner);
      _toWatch.remove(event.name);
    });
  }

  void dispose() {
    _subscription.cancel().then((_) => _client.close());
  }

  void registerWatch(String dbusname, _Callback cb, [String? debugName]) {
    if (!_toWatch.containsKey(dbusname)) {
      _toWatch[dbusname] = cb;
    }
  }
}
