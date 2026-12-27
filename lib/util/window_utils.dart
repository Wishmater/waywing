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

typedef LayerWindowKey = ({String? monitor, FiloLayer layer});
typedef LayerView = ({Monitor monitor, Layer layer});
typedef EdgeWindowKey = ({String? output, ScreenEdge side});

/// Owns the layer windows that make up the shell.
///
/// There is one main window per configured `(monitor, layer)` pair. One
/// additional layer surface per screen edge and output reserves space for that
/// side's exclusive size.
class WaywingWindowManager extends ChangeNotifier {
  WaywingWindowManager(this.owner);

  final FiloWindowingOwner owner;

  final Map<LayerWindowKey, _LayerWindow> _windows = {};
  final Map<EdgeWindowKey, _EdgeWindow> _edges = {};
  final Map<String, _AuxiliaryWindow> _auxiliary = {};

  bool _initialized = false;
  bool _updateScheduled = false;

  /// Creates the initial layer windows. Must be called once, after the
  /// windowing owner is installed and the config is loaded.
  void initialize() {
    if (_initialized) return;
    _initialized = true;
    owner.backend.observeOutputs(
      FiloOutputObserver(
        onAdd: (_) => scheduleUpdate(),
        onRemove: (_) => scheduleUpdate(),
        onUpdate: (_) => scheduleUpdate(),
      ),
    );
    updateSync();
  }

  int? _resolveOutput(String? output) {
    if (owner.outputs.isEmpty) return null;
    if (output == null) return 0;

    for (final candidate in owner.outputs) {
      if (candidate.name == output) return candidate.id;
    }
    return null;
  }

  /// Applies the current config to the layer windows immediately.
  ///
  /// Must be called outside the build phase. Use [scheduleUpdate] when the
  /// call may originate from a build.
  ///
  /// Windows are keyed by output and layer, so changing either recreates the
  /// window. If only the wings of an existing window changed, the window is
  /// left alone and its [Monitor]/[Layer] values are updated.
  void updateSync() {
    if (!_initialized) return;

    final desired = _desiredViews();
    var changed = false;

    for (final key in _windows.keys.toList()) {
      final window = _windows[key]!;
      final resolved = _resolveOutput(key.monitor);
      if (window.controller.isDestroyed ||
          !desired.containsKey(key) ||
          resolved == null ||
          window.outputId != resolved) {
        _logger.debug("Removing layer window for monitor ${_outputLabel(key.monitor)} layer ${key.layer.name}");
        _windows.remove(key);
        _scheduleDestroy(window.controller);
        changed = true;
      }
    }

    for (final entry in desired.entries) {
      final resolved = _resolveOutput(entry.key.monitor);
      if (resolved == null) continue;

      final existing = _windows[entry.key];
      if (existing == null) {
        _logger.debug(
          "Creating layer window for monitor ${_outputLabel(entry.key.monitor)} layer ${entry.key.layer.name}",
        );
        final window = _createWindow(entry.value, resolved);
        if (window != null) {
          _windows[entry.key] = window;
          changed = true;
        }
      } else if (_updateWindowStructure(existing, entry.value)) {
        changed = true;
      }
    }

    if (_reconcileEdges()) changed = true;

    for (final entry in _auxiliary.entries.toList()) {
      final window = entry.value;
      if (window.controller.isDestroyed || _resolveOutput(window.output) != window.outputId) {
        _logger.debug("Removing auxiliary layer window '${entry.key}' on output ${_outputLabel(window.output)}");
        _auxiliary.remove(entry.key);
        _scheduleDestroy(window.controller);
        changed = true;
      }
    }

    // Wings may have moved or changed size after the exclusive zones changed.
    for (final window in _windows.values) {
      InputRegionController.notifyConfigChange(window.controller.viewId);
    }

    if (changed) notifyListeners();
  }

  /// Schedules [updateSync] for after the current frame.
  ///
  /// Calls can come from build/initState while wings update their exclusive
  /// sizes. Creating or destroying windows there is unsafe.
  void scheduleUpdate() {
    if (!_initialized || _updateScheduled) return;
    _updateScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateScheduled = false;
      updateSync();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Output name of the layer window that renders [viewId], or `null` when the
  /// view is not one of the managed layer windows.
  String? outputForViewId(int viewId) {
    for (final window in _windows.values) {
      if (window.controller.viewId == viewId) return window.monitor.id;
    }
    return null;
  }

  /// Shows an on-demand auxiliary layer surface, replacing an existing window
  /// with the same [id]. Returns false when the output does not exist or the
  /// surface cannot be created.
  bool showAuxiliaryLayerWindow({
    required String id,
    required String? output,
    required WidgetBuilder builder,
    FiloLayer layer = FiloLayer.overlay,
    FiloLayerKeyboardInteractivity keyboardInteractivity = FiloLayerKeyboardInteractivity.exclusive,
    bool acceptsInput = true,
    String? namespace,
  }) {
    final outputId = _resolveOutput(output);
    if (outputId == null) return false;
    hideAuxiliaryLayerWindow(id);

    final controller = _tryCreateSurface(
      "the auxiliary layer window '$id' on output ${_outputLabel(output)}",
      FiloLayerSurface(
        layer: layer,
        anchors: FiloLayerAnchors.all,
        exclusiveZone: -1,
        keyboardInteractivity: keyboardInteractivity,
        namespace: namespace ?? "waywing-aux-$id-${_outputLabel(output)}",
        acceptsInput: acceptsInput,
        output: outputId,
      ),
      size: Size.zero,
      sizedToContent: true,
    );
    if (controller == null) return false;

    _auxiliary[id] = _AuxiliaryWindow(
      controller: controller,
      output: output,
      outputId: outputId,
      builder: builder,
    );
    notifyListeners();
    return true;
  }

  void hideAuxiliaryLayerWindow(String id) {
    final window = _auxiliary.remove(id);
    if (window == null) return;
    _scheduleDestroy(window.controller);
    notifyListeners();
  }

  bool hasAuxiliaryLayerWindow(String id) {
    final window = _auxiliary[id];
    return window != null && !window.controller.isDestroyed;
  }

  /// Builds the views for every layer window and active edge spacer.
  List<Widget> buildViews(
    Widget Function(FiloLayerWindowController controller, Monitor monitor, Layer layer) buildLayer,
  ) {
    assert(_initialized);
    final result = <Widget>[];

    // ViewCollection diffs keyed children like any multi-child widget, so a
    // stable local key is enough to survive reorders; GlobalKey is not needed.
    for (final window in _windows.values) {
      final controller = window.controller;
      result.add(
        FiloLayerWindow(
          key: ObjectKey(controller),
          controller: controller,
          child: buildLayer(controller, window.monitor, window.layer),
        ),
      );
    }

    for (final edge in _edges.values) {
      final controller = edge.controller;
      result.add(
        FiloLayerWindow(
          key: ObjectKey(controller),
          controller: controller,
          child: const ColoredBox(
            color: Color(0x00000000),
            child: SizedBox.expand(),
          ),
        ),
      );
    }

    for (final window in _auxiliary.values) {
      final controller = window.controller;
      result.add(
        FiloLayerWindow(
          key: ObjectKey(controller),
          controller: controller,
          child: Builder(builder: window.builder),
        ),
      );
    }

    return result;
  }

  Map<LayerWindowKey, LayerView> _desiredViews() {
    final desired = <LayerWindowKey, LayerView>{};
    for (final monitor in mainConfig.monitors) {
      for (final layer in monitor.layers) {
        desired[(monitor: monitor.id, layer: layer.layer)] = (monitor: monitor, layer: layer);
      }
    }
    return desired;
  }

  bool _updateWindowStructure(_LayerWindow window, LayerView view) {
    final signature = _structureSignature(view.monitor);
    window
      ..monitor = view.monitor
      ..layer = view.layer;
    if (window.structureSignature == signature) return false;
    window.structureSignature = signature;
    return true;
  }

  _LayerWindow? _createWindow(LayerView view, int? outputId) {
    final controller = _tryCreateSurface(
      "the ${view.layer.layer.name} layer on output ${_outputLabel(view.monitor.id)}",
      FiloLayerSurface(
        layer: view.layer.layer,
        anchors: FiloLayerAnchors.all,
        exclusiveZone: -1,
        keyboardInteractivity: view.layer.requestKeyboardFocus
            ? FiloLayerKeyboardInteractivity.onDemand
            : FiloLayerKeyboardInteractivity.none,
        namespace: "waywing-${_outputLabel(view.monitor.id)}-${view.layer.layer}.",
        acceptsInput: false,
        output: outputId,
      ),
      // Both axes are anchored to opposite edges, so the compositor owns them.
      size: Size.zero,
      sizedToContent: true,
    );
    if (controller == null) return null;
    return _LayerWindow(controller: controller, monitor: view.monitor, layer: view.layer, outputId: outputId);
  }

  /// Reconciles the edge spacers and returns whether the set of controllers
  /// changed.
  bool _reconcileEdges() {
    final sizesByOutput = <String?, EdgeInsets>{};
    for (final key in _windows.keys) {
      sizesByOutput.putIfAbsent(key.monitor, () => mainConfig.exclusiveSizeForMonitor(key.monitor).value);
    }

    final desired = <EdgeWindowKey, int>{};
    for (final entry in sizesByOutput.entries) {
      for (final side in ScreenEdge.values) {
        final size = _edgeValue(entry.value, side).round();
        if (size > 0) desired[(output: entry.key, side: side)] = size;
      }
    }

    var changed = false;

    for (final entry in _edges.entries.toList()) {
      final size = desired.remove(entry.key);
      final edge = entry.value;
      final outputId = _resolveOutput(entry.key.output);
      if (size != null && outputId != null && !edge.controller.isDestroyed && edge.outputId == outputId) {
        if (edge.controller.layerSurface.exclusiveZone != size) {
          edge.controller.setExclusiveZone(size);
        }
        continue;
      }
      _logger.debug("Removing edge layer for ${entry.key.side} on output ${_outputLabel(entry.key.output)}");
      _edges.remove(entry.key);
      _scheduleDestroy(edge.controller);
      changed = true;
    }

    for (final entry in desired.entries) {
      final outputId = _resolveOutput(entry.key.output);
      if (outputId == null) continue;
      _logger.trace(
        "Creating edge layer for ${entry.key.side} on output ${_outputLabel(entry.key.output)} with exclusive size ${entry.value}",
      );
      final controller = _createEdge(entry.key.side, entry.key.output, entry.value, outputId);
      if (controller != null) {
        _edges[entry.key] = _EdgeWindow(controller: controller, outputId: outputId);
        changed = true;
      }
    }

    return changed;
  }

  FiloLayerWindowController? _createEdge(ScreenEdge side, String? output, int exclusiveSize, int? outputId) {
    return _tryCreateSurface(
      "the edge layer for $side on output ${_outputLabel(output)}",
      FiloLayerSurface(
        layer: FiloLayer.background,
        anchors: side.layerAnchors,
        exclusiveZone: exclusiveSize,
        keyboardInteractivity: FiloLayerKeyboardInteractivity.none,
        namespace: "waywing-${_outputLabel(output)}-edge-${side.name}",
        acceptsInput: false,
        output: outputId,
      ),
      size: _edgeSize(side),
      sizedToContent: false,
    );
  }

  FiloLayerWindowController? _tryCreateSurface(
    String description,
    FiloLayerSurface surface, {
    required Size size,
    required bool sizedToContent,
  }) {
    try {
      return owner.createLayerWindowController(
        delegate: _LayerWindowDelegate(scheduleUpdate),
        layerSurface: surface,
        size: size,
        sizedToContent: sizedToContent,
        reuseImplicitView: false,
      );
    } catch (error, stackTrace) {
      _logger.error("Failed to create $description. Skipping this surface.", error: error, stackTrace: stackTrace);
      return null;
    }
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
      owner.backend.observeOutputs(null);
      final controllers = [
        ..._windows.values.map((e) => e.controller),
        ..._edges.values.map((e) => e.controller),
        ..._auxiliary.values.map((e) => e.controller),
      ];
      _windows.clear();
      _edges.clear();
      _auxiliary.clear();
      _initialized = false;
      for (final controller in controllers) {
        controller.destroy();
      }
    }
    super.dispose();
  }
}

class _LayerWindow {
  _LayerWindow({required this.controller, required this.monitor, required this.layer, required this.outputId})
    : structureSignature = _structureSignature(monitor);

  final FiloLayerWindowController controller;
  final int? outputId;
  Monitor monitor;
  Layer layer;
  String structureSignature;
}

class _EdgeWindow {
  _EdgeWindow({required this.controller, required this.outputId});

  final FiloLayerWindowController controller;
  final int? outputId;
}

class _AuxiliaryWindow {
  _AuxiliaryWindow({
    required this.controller,
    required this.output,
    required this.outputId,
    required this.builder,
  });

  final FiloLayerWindowController controller;
  final String? output;
  final int outputId;
  final WidgetBuilder builder;
}

String _structureSignature(Monitor monitor) {
  final buffer = StringBuffer(_outputLabel(monitor.id));
  for (final layer in monitor.layers) {
    buffer.write("|${layer.layer.name}:${layer.requestKeyboardFocus}:");
    for (final wing in layer.wings) {
      buffer.write("${wing.uniqueId},");
    }
  }
  return buffer.toString();
}

String _outputLabel(String? output) => output ?? "default";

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

class _LayerWindowDelegate with WindowControllerDelegate {
  _LayerWindowDelegate(this.onDestroyed);

  final VoidCallback onDestroyed;

  @override
  void onWindowDestroyed() => onDestroyed();
}
