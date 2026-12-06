// ignore_for_file: implementation_imports, invalid_use_of_internal_member

import "package:filo_windowing/filo_windowing.dart";
import "package:flutter/src/widgets/_window.dart";
import "package:flutter/widgets.dart";
import "package:waywing/core/config.dart";
import "package:waywing/core/screen_edge.dart";
import "package:waywing/util/logger.dart";
import "package:waywing/widgets/input_region.dart";

final _logger = mainLogger.clone(properties: [LogType("WaywingWindows")]);

/// The window manager for this isolate. Assigned during startup, before the
/// root widget is built.
late final WaywingWindowManager windowManager;

typedef LayerWindowKey = ({int monitor, FiloLayer layer});

/// Owns the layer windows that make up the shell.
///
/// There is one main window per configured `(monitor, layer)` pair. One
/// additional layer surface per screen edge and output reserves space for that
/// side's exclusive size.
class WaywingWindowManager extends ChangeNotifier {
  WaywingWindowManager(this.owner);

  final FiloWindowingOwner owner;

  final Map<LayerWindowKey, _LayerWindow> _windows = {};
  final Map<int, Map<ScreenEdge, FiloLayerWindowController>> _edges = {};

  late Map<int, GlobalKey> savedGlobalKeys = {};

  bool _initialized = false;
  bool _updateScheduled = false;

  bool get isInitialized => _initialized;

  Iterable<FiloLayerWindowController> get layerControllers => _windows.values.map((e) => e.controller);

  Iterable<FiloLayerWindowController> get edgeControllers => _edges.values.expand((e) => e.values);

  /// Creates the initial layer windows. Must be called once, after the
  /// windowing owner is installed and the config is loaded.
  void initialize() {
    if (_initialized) return;
    _initialized = true;

    for (final monitor in mainConfig.monitors) {
      for (final layer in monitor.layers) {
        final key = (monitor: monitor.id, layer: layer.layer);
        _windows.putIfAbsent(
          key,
          () => _createWindow(monitor.id, layer.layer, layer.requestKeyboardFocus),
        );
      }
    }
  }

  /// Applies the current config to the layer windows.
  ///
  /// A layer surface's output and layer cannot change after creation, so those
  /// windows are recreated. If only the wings of an existing window changed,
  /// the window is left alone and the per-window config watcher rebuilds its
  /// contents.
  void update() {
    if (!_initialized) return;

    final desired = <LayerWindowKey, Layer>{};
    for (final monitor in mainConfig.monitors) {
      for (final layer in monitor.layers) {
        desired[(monitor: monitor.id, layer: layer.layer)] = layer;
      }
    }

    var changed = false;

    for (final key in _windows.keys.toList()) {
      if (!desired.containsKey(key)) {
        _logger.debug("Removing layer window for monitor ${key.monitor} layer ${key.layer.name}");
        final old = _windows.remove(key)!;
        _scheduleDestroy(old.controller);
        changed = true;
      }
    }

    for (final entry in desired.entries) {
      if (_windows.containsKey(entry.key)) continue;
      _logger.debug("Creating layer window for monitor ${entry.key.monitor} layer ${entry.key.layer.name}");
      _windows[entry.key] = _createWindow(
        entry.key.monitor,
        entry.key.layer,
        entry.value.requestKeyboardFocus,
      );
      changed = true;
    }

    if (_reconcileEdges()) changed = true;

    // Wings may have moved or changed size after the exclusive zones changed. // TODO: 1 what????
    for (final window in _windows.values) {
      InputRegionController.notifyConfigChange(window.controller.viewId);
    }

    if (changed) notifyListeners();
  }

  /// Schedules [update] for after the current frame.
  ///
  /// Calls can come from build/initState while wings update their exclusive
  /// sizes. Creating or destroying windows there is unsafe.
  void scheduleUpdate() {
    if (!_initialized || _updateScheduled) return;
    _updateScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateScheduled = false;
      update();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Builds the views for every layer window and active edge spacer.
  List<Widget> buildViews(
    Widget Function(int monitor, FiloLayer layer, FiloLayerWindowController controller) buildLayer,
  ) {
    assert(_initialized);
    final Map<int, GlobalKey> globalKeys = {};
    final result = <Widget>[];

    for (final entry in _windows.entries) {
      final controller = entry.value.controller;
      final globalKey = savedGlobalKeys[controller.viewId] ?? GlobalKey();
      globalKeys[controller.viewId] = globalKey;
      result.add(
        FiloLayerWindow(
          key: globalKey,
          controller: controller,
          child: buildLayer(entry.key.monitor, entry.key.layer, controller),
        ),
      );
    }

    for (final edges in _edges.values) {
      for (final controller in edges.values) {
        final globalKey = savedGlobalKeys[controller.viewId] ?? GlobalKey();
        globalKeys[controller.viewId] = globalKey;
        result.add(
          FiloLayerWindow(
            key: globalKey,
            controller: controller,
            child: const ColoredBox(
              // Paint at least one frame so the layer surface is mapped and its
              // exclusive zone is applied. The surface is only one pixel thick.
              color: Color(0x00000000),
              child: SizedBox.expand(),
            ),
          ),
        );
      }
    }

    savedGlobalKeys = globalKeys;
    return result;
  }

  _LayerWindow _createWindow(int monitor, FiloLayer layer, bool requestKeyboardFocus) {
    final (:controller, :output) = _createWithFallback(monitor, layer, requestKeyboardFocus);
    return _LayerWindow(controller: controller, actualOutput: output);
  }

  ({FiloLayerWindowController controller, int output}) _createWithFallback(
    int requestedOutput,
    FiloLayer layer,
    bool requestKeyboardFocus,
  ) {
    try {
      return (
        controller: _createLayerWindow(requestedOutput, layer, requestKeyboardFocus),
        output: requestedOutput,
      );
    } on FiloWindowingException catch (error, stackTrace) {
      if (requestedOutput == -1) rethrow;
      _logger.error(
        "Failed to create the ${layer.name} layer on output $requestedOutput, falling back to the compositor default",
        error: error,
        stackTrace: stackTrace,
      );
      return (
        controller: _createLayerWindow(-1, layer, requestKeyboardFocus),
        output: -1,
      );
    }
  }

  FiloLayerWindowController _createLayerWindow(int output, FiloLayer layer, bool requestKeyboardFocus) {
    return owner.createLayerWindowController(
      delegate: _LayerWindowDelegate(),
      layerSurface: FiloLayerSurface(
        layer: layer,
        anchors: FiloLayerAnchors.all,
        exclusiveZone: -1,
        keyboardInteractivity: requestKeyboardFocus
            ? FiloLayerKeyboardInteractivity.onDemand
            : FiloLayerKeyboardInteractivity.none,
        namespace: "waywing-$output-$layer.",
        acceptsInput: false,
        output: output,
      ),
      // Both axes are anchored to opposite edges, so the compositor owns them.
      size: Size.zero,
      sizedToContent: true,
      reuseImplicitView: false,
    );
  }

  /// Reconciles the edge spacers and returns whether the set of controllers
  /// changed.
  bool _reconcileEdges() {
    final sizesByOutput = <int, EdgeInsets>{};
    final seenMonitors = <int>{};
    for (final entry in _windows.entries) {
      final monitor = entry.key.monitor;
      if (!seenMonitors.add(monitor)) continue;
      final size = mainConfig.exclusiveSizeForMonitor(monitor).value;
      sizesByOutput.update(entry.value.actualOutput, (value) => value + size, ifAbsent: () => size);
    }

    var changed = false;

    for (final output in _edges.keys.toList()) {
      if (sizesByOutput.containsKey(output)) continue;
      _logger.debug("Removing all edge layers for output $output");
      for (final controller in _edges.remove(output)!.values) {
        _scheduleDestroy(controller);
      }
      changed = true;
    }

    for (final entry in sizesByOutput.entries) {
      final output = entry.key;
      final edges = _edges.putIfAbsent(output, () => {});
      for (final side in ScreenEdge.values) {
        final exclusiveSize = _edgeValue(entry.value, side).round();
        final existing = edges[side];

        if (exclusiveSize > 0 && existing == null) {
          _logger.trace("Creating edge layer for $side on output $output with exclusive size $exclusiveSize");
          final controller = _tryCreateEdge(side, output, exclusiveSize);
          if (controller != null) {
            edges[side] = controller;
            changed = true;
          }
        } else if (exclusiveSize <= 0 && existing != null) {
          _logger.trace("Removing edge layer for $side on output $output");
          edges.remove(side);
          _scheduleDestroy(existing);
          changed = true;
        } else if (exclusiveSize > 0 && existing != null) {
          existing.setExclusiveZone(exclusiveSize);
        }
      }
    }

    return changed;
  }

  FiloLayerWindowController? _tryCreateEdge(ScreenEdge side, int output, int exclusiveSize) {
    try {
      return _createEdge(side, output, exclusiveSize);
    } on FiloWindowingException catch (error, stackTrace) {
      _logger.error(
        "Failed to create the edge layer for $side on output $output",
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  FiloLayerWindowController _createEdge(ScreenEdge side, int output, int exclusiveSize) {
    late final FiloLayerWindowController controller;
    controller = owner.createLayerWindowController(
      delegate: _LayerWindowDelegate(() {
        final edges = _edges[output];
        if (identical(edges?[side], controller)) {
          edges!.remove(side);
          notifyListeners();
        }
      }),
      layerSurface: FiloLayerSurface(
        layer: FiloLayer.background,
        anchors: side.layerAnchors,
        exclusiveZone: exclusiveSize,
        keyboardInteractivity: FiloLayerKeyboardInteractivity.none,
        namespace: "waywing-$output-edge-${side.name}",
        acceptsInput: false,
        output: output,
      ),
      size: _edgeSize(side),
      sizedToContent: false,
      reuseImplicitView: false,
    );
    return controller;
  }

  void _scheduleDestroy(FiloLayerWindowController controller) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.destroy();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void dispose() {
    if (_initialized) {
      final controllers = [
        ..._windows.values.map((e) => e.controller),
        ..._edges.values.expand((e) => e.values),
      ];
      _windows.clear();
      _edges.clear();
      _initialized = false;
      for (final controller in controllers) {
        controller.destroy();
      }
    }
    super.dispose();
  }
}

class _LayerWindow {
  _LayerWindow({required this.controller, required this.actualOutput});

  final FiloLayerWindowController controller;
  final int actualOutput;
}

double _edgeValue(EdgeInsets insets, ScreenEdge side) {
  return switch (side) {
    ScreenEdge.left => insets.left,
    ScreenEdge.right => insets.right,
    ScreenEdge.top => insets.top,
    ScreenEdge.bottom => insets.bottom,
  };
}

Size _edgeSize(ScreenEdge side) {
  return switch (side) {
    // The compositor owns the stretched axis; keep the other one at one pixel.
    ScreenEdge.top || ScreenEdge.bottom => const Size(0, 1),
    ScreenEdge.left || ScreenEdge.right => const Size(1, 0),
  };
}

class _LayerWindowDelegate with RegularWindowControllerDelegate {
  _LayerWindowDelegate([this.onDestroyed]);

  final VoidCallback? onDestroyed;

  @override
  void onWindowDestroyed() => onDestroyed?.call();
}

/// Applies the current config to the shell windows.
void updateWindows() {
  windowManager.scheduleUpdate();
}
