import "dart:async";

import "package:args/args.dart";
import "package:dartx/dartx_io.dart";
import "package:filo_windowing/filo_windowing.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:hive_ce/hive.dart";
import "package:path/path.dart" as path;
import "package:waywing/core/config.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/core/server.dart";
import "package:waywing/core/theme.dart";
import "package:waywing/core/wing.dart";
import "package:waywing/util/derived_value_notifier.dart";
import "package:waywing/util/logger.dart";
import "package:waywing/util/window_utils.dart";
import "package:waywing/widgets/config_changes_watcher.dart";
import "package:waywing/widgets/input_region.dart";
import "package:waywing/widgets/keyboard_focus.dart";
import "package:waywing/widgets/winged_widgets/winged_popover_provider.dart";
import "package:xdg_icons/xdg_icons.dart";

late final FiloWindowingOwner owner;

void main(List<String> args) async {
  final cliparser = ArgParser()
    ..addOption(
      "config",
      abbr: "c",
      help: "Optional custom path to config file",
    );

  final results = cliparser.parse(args);
  customConfigPath = results["config"];

  runZonedGuarded(
    startApp,
    (dynamic error, StackTrace stackTrace) {
      mainLogger.error(
        "TOP LEVEL RUN ZONE GUARDED ERROR",
        error: error,
        stackTrace: stackTrace,
      );
    },
  );
}

Future<void> startApp() async {
  await initializeLogger();
  await reloadConfig(await getConfigurationString(), path.normalize(path.absolute(getConfigurationFilePath())));

  WaywingServer.create(
    mainConfig.socketPath ?? path.join(mainRuntimeDir.path, "waywing.sock"),
    mainLogger.clone(properties: [LogType("WaywingServer")]),
  );
  WaywingServer.instance.init();

  owner = installFiloWindowing();
  windowManager = WaywingWindowManager(owner);

  mainLogger.debug("Done setting initial window config, running app...");

  FlutterError.onError = (details) {
    mainLogger.error(
      "${details.context?.toDescription()} ${details.summary.toDescription()}",
      error: details.exception,
      stackTrace: details.stack,
    );
    if (!kReleaseMode) {
      FlutterError.presentError(details);
    }
  };

  Hive.init(mainDataHomeDir.directory("hivedb").absolute.path);

  runWidget(App());
}

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => AppState();
}

class AppState extends State<App> {
  @override
  void initState() {
    super.initState();
    windowManager.initialize();
  }

  @override
  void dispose() {
    windowManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ConfigWatcherController.instance.start(context);
    return ListenableBuilder(
      listenable: windowManager,
      builder: (context, child) {
        return ViewCollection(
          views: windowManager.buildViews(
            (monitor, layer, controller) {
              print("PASS $monitor $layer");
              return WindowApp(
                controller: controller,
                monitorId: monitor,
                layerType: layer,
              );
            },
          ),
        );
      },
    );
  }
}

/// One window's widget tree.
///
/// Each layer surface has its own keyboard focus service and config watcher
/// listener, so a config reload only rebuilds this window.
class WindowApp extends StatefulWidget {
  final FiloLayerWindowController controller;
  final int monitorId;
  final FiloLayer layerType;

  const WindowApp({
    required this.controller,
    required this.monitorId,
    required this.layerType,
    super.key,
  });

  @override
  State<WindowApp> createState() => _WindowAppState();
}

class _WindowAppState extends State<WindowApp> {
  late final KeyboardFocusService _keyboardService;

  @override
  void initState() {
    super.initState();
    _keyboardService = KeyboardFocusService(
      widget.controller,
      requestKeyboardFocus: _currentLayer?.requestKeyboardFocus ?? mainConfig.defaultRequestKeyboardFocus,
    );
  }

  Monitor? get _currentMonitor {
    for (final monitor in mainConfig.monitors) {
      if (monitor.id == widget.monitorId) return monitor;
    }
    return null;
  }

  Layer? get _currentLayer {
    final monitor = _currentMonitor;
    if (monitor == null) return null;
    for (final layer in monitor.layers) {
      if (layer.layer == widget.layerType) return layer;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return InputRegion.negative(
      viewId: widget.controller.viewId,
      child: ConfigChangeWatcher(
        builder: (context) {
          final monitor = _currentMonitor;
          final layer = _currentLayer;
          if (monitor == null || layer == null) {
            return const SizedBox.shrink();
          }
          _keyboardService.updateRequestKeyboardFocus(layer.requestKeyboardFocus);
          return _buildApp(context, monitor, layer);
        },
      ),
    );
  }

  Widget _buildApp(BuildContext context, Monitor monitor, Layer layer) {
    final waywingTheme = WaywingTheme(mainConfig.theme);
    return KeyboardFocusProvider(
      keyboardService: _keyboardService,
      child: MaterialApp(
        title: "WayWing",
        debugShowCheckedModeBanner: false,
        themeMode: mainConfig.theme.mode,
        theme: waywingTheme.themeLight,
        darkTheme: waywingTheme.themeDark,
        themeAnimationStyle: mainConfig.enableAnimations ? null : AnimationStyle.noAnimation,
        themeAnimationDuration: Duration(milliseconds: 1000),
        themeAnimationCurve: Curves.easeOutCubic,
        home: Builder(
          builder: (context) {
            final theme = Theme.of(context);
            // The text/icon size configuration needs to happen here because the default
            // text has all sizes in null... aparently is MaterialApp who fill the sizes
            return Theme(
              data: theme.copyWith(
                textTheme: theme.textTheme.apply(
                  fontSizeFactor: mainConfig.theme.fontSizeScaleFactor,
                ),
                iconTheme: theme.iconTheme.copyWith(
                  size: mainConfig.theme.iconSizeAdapted,
                ),
              ),
              child: XdgIconTheme(
                data: XdgIconThemeData(
                  size: mainConfig.theme.iconSizeAdapted.round(),
                ),
                child: Scaffold(
                  backgroundColor: Colors.transparent,
                  body: WingedPopoverProvider(
                    child: _WingsWidget(monitor: monitor, layer: layer),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WingsWidget extends StatefulWidget {
  final Monitor monitor;
  final Layer layer;

  const _WingsWidget({required this.monitor, required this.layer});

  @override
  State<_WingsWidget> createState() => _WingsWidgetState();
}

class _WingsWidgetState extends State<_WingsWidget> {
  Map<Wing, GlobalKey> savedGlobalKeys = {};
  final Map<Wing, ({String previousIds, DerivedValueNotifier<EdgeInsets> notifier})> _reservedSpaces = {};

  @override
  void dispose() {
    for (final entry in _reservedSpaces.values) {
      entry.notifier.dispose();
    }
    super.dispose();
  }

  DerivedValueNotifier<EdgeInsets> _reservedSpaceFor(Wing wing, List<Wing> previousWings) {
    final previousIds = previousWings.map((e) => e.uniqueId).join("|");
    final existing = _reservedSpaces[wing];
    if (existing != null && existing.previousIds == previousIds) {
      return existing.notifier;
    }
    existing?.notifier.dispose();
    final dependencies = [for (final previous in previousWings) previous.exclusiveSize];
    final notifier = DerivedValueNotifier(
      dependencies: dependencies,
      derive: () => dependencies.fold(EdgeInsets.zero, (a, b) => a + b.value),
    );
    _reservedSpaces[wing] = (previousIds: previousIds, notifier: notifier);
    return notifier;
  }

  @override
  Widget build(BuildContext context) {
    // Layers and wings are laid out in declaration order across the whole
    // monitor, so a wing in a higher layer still sees the space reserved by
    // wings in lower layers.
    final previousWings = <Wing>[];
    for (final layer in widget.monitor.layers) {
      if (identical(layer, widget.layer)) break;
      previousWings.addAll(layer.wings);
    }

    final wingWidgets = <Widget>[];
    final Map<Wing, GlobalKey> globalKeys = {};
    for (final wing in widget.layer.wings) {
      final reservedSpace = _reservedSpaceFor(wing, previousWings);
      final globalKey = savedGlobalKeys[wing] ?? GlobalKey();
      globalKeys[wing] = globalKey;
      wingWidgets.add(
        FutureBuilder(
          key: globalKey,
          future: featherRegistry.awaitInitialization(wing),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return SizedBox.shrink();
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return SizedBox.shrink();
            }
            return ValueListenableBuilder(
              valueListenable: reservedSpace,
              builder: (context, reservedSpace, _) {
                return wing.buildWing(context, reservedSpace);
              },
            );
          },
        ),
      );
      previousWings.add(wing);
    }
    _reservedSpaces.removeWhere((wing, entry) {
      if (globalKeys.containsKey(wing)) return false;
      entry.notifier.dispose();
      return true;
    });
    savedGlobalKeys = globalKeys;
    return Stack(
      fit: StackFit.expand,
      children: wingWidgets.reversed.toList(),
    );
  }
}
