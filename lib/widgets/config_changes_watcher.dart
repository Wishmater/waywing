import "dart:async";
import "dart:io";

import "package:flutter/widgets.dart";
import "package:watcher/watcher.dart" as watcher;
import "package:waywing/core/config.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/core/service_registry.dart";
import "package:waywing/util/logger.dart";
import "package:waywing/util/window_utils.dart";

final _logger = mainLogger.clone(properties: [LogType("ConfigWatcher")]);

/// Reloads the config and rebuilds every window that is listening.
///
/// The file watcher and reload pipeline are shared, so having one
/// [ConfigChangeWatcher] per window does not cause multiple reloads.
class ConfigWatcherController {
  ConfigWatcherController._();

  static final ConfigWatcherController instance = ConfigWatcherController._();

  /// Incremented after a successful config reload.
  final ValueNotifier<int> generation = ValueNotifier(0);

  bool _started = false;
  BuildContext? _context;
  Future<void>? _running;
  Future<void>? _waiting;

  /// Starts watching the config file once. Safe to call on every root build.
  void start(BuildContext context) {
    _context = context;
    if (_started) return;
    _started = true;
    mainConfig.exclusiveSizeChanges.addListener(windowManager.scheduleUpdate);
    featherRegistry.onConfigUpdated(context);
    windowManager.scheduleUpdate();
    _watch();
  }

  Future<void> _watch() async {
    final filepath = getConfigurationFilePath();
    while (true) {
      final watcherInstance = watcher.DirectoryWatcher(File(filepath).parent.path);
      _logger.trace("watching directory for configuration reset ${watcherInstance.path}");
      final completer = Completer<void>();
      watcherInstance.events.listen(
        (event) {
          if (event.path == filepath) {
            if (event.type == watcher.ChangeType.REMOVE) {
              return;
            }
            _logger.trace("watch configuration file event $event");
            reload();
          }
        },
        onError: (e) {
          _logger.error("watching directory error $e");
        },
        onDone: () async {
          _logger.debug("watching directory end");
          completer.complete();
        },
        cancelOnError: false,
      );
      await completer.future;
      await Future.delayed(Duration(milliseconds: 100));
    }
  }

  Future<void> reload() async {
    final id = DateTime.now().microsecondsSinceEpoch;
    _logger.debug("call reload() $id");
    final completer = Completer<void>();
    if (_running != null) {
      if (_waiting != null) {
        return _waiting;
      }
      _waiting = completer.future;
      await _running;
      _waiting = null;
    }
    _running = completer.future;
    _logger.debug("execute reload() $id");

    final context = _context;
    final oldConfig = mainConfig;
    oldConfig.exclusiveSizeChanges.removeListener(windowManager.scheduleUpdate);
    var listenerAdded = false;
    try {
      if (context == null) {
        _logger.error("Trying to reload the config before the app is mounted");
        return;
      }

      String content = defaultConfig;
      final file = File(getConfigurationFilePath());
      if (file.existsSync()) {
        content = await file.readAsString();
      } else {
        _logger.warning("Configuration file not found");
      }
      if (!context.mounted) {
        // The app is shutting down, so there is nothing left to apply this to.
        return;
      }
      await reloadConfig(content, file.existsSync() ? file.absolute.path : null);

      // The context can unmount while the config is parsed; applying it then
      // would leave a half-updated shell behind.
      if (!context.mounted) return;

      final newConfig = mainConfig;
      newConfig.exclusiveSizeChanges.addListener(windowManager.scheduleUpdate);
      listenerAdded = true;

      // Adding the listener before feathers are updated means a wing whose
      // exclusive size changes during the update already schedules the edge
      // reconciliation.
      featherRegistry.onConfigUpdated(context);
      serviceRegistry.onConfigUpdated();
      // Reconcile synchronously so window content sees the new Monitor/Layer
      // values before generation triggers the per-window rebuilds.
      windowManager.updateSync();

      generation.value++;
    } catch (error, stackTrace) {
      _logger.error("Failed to reload config", error: error, stackTrace: stackTrace);
    } finally {
      if (!listenerAdded) {
        // Keep the old config listening so a later edit can recover.
        mainConfig.exclusiveSizeChanges.addListener(windowManager.scheduleUpdate);
      }
      completer.complete();
      _running = null;
    }
  }
}

class ConfigChangeWatcher extends StatefulWidget {
  final WidgetBuilder builder;

  const ConfigChangeWatcher({required this.builder, super.key});

  @override
  State<ConfigChangeWatcher> createState() => _ConfigChangeWatcherState();
}

class _ConfigChangeWatcherState extends State<ConfigChangeWatcher> {
  @override
  void initState() {
    super.initState();
    ConfigWatcherController.instance.generation.addListener(_onGenerationChanged);
  }

  void _onGenerationChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    ConfigWatcherController.instance.generation.removeListener(_onGenerationChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context);
  }
}
