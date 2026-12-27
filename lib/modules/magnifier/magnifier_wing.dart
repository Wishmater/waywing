import "package:config/config.dart";
import "package:config_gen/config_gen.dart";
import "package:flutter/widgets.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/core/server.dart";
import "package:waywing/core/service_registry.dart";
import "package:waywing/core/wing.dart";
import "package:waywing/modules/magnifier/magnifier_overlay.dart";
import "package:waywing/modules/magnifier/screen_capture.dart";
import "package:waywing/services/compositors/compositor.dart";
import "package:waywing/util/config_fields.dart";
import "package:waywing/util/window_utils.dart";

part "magnifier_wing.config.dart";

class MagnifierWing extends Wing<MagnifierConfig> {
  MagnifierWing._();

  static void registerFeather(RegisterFeatherCallback<MagnifierWing, MagnifierConfig> registerFeather) {
    registerFeather(
      "Magnifier",
      FeatherRegistration(
        constructor: MagnifierWing._,
        schemaBuilder: () => MagnifierConfig.schema,
        configBuilder: MagnifierConfig.fromBlock,
      ),
    );
  }

  @override
  String get name => "Magnifier";

  late final CompositorService _compositor;
  MagnifierSession? _session;
  bool _disposed = false;

  String get _windowId => "magnifier-$uniqueId";

  @override
  Future<void> init(BuildContext context) async {
    _compositor = await serviceRegistry.requestService<CompositorService>(this);
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    _session = null;
    windowManager.hideAuxiliaryLayerWindow(_windowId);
  }

  @override
  late final Map<String, WaywingAction>? actions = {
    "toggle": WaywingAction("Toggle the magnifier lens", (_, _) => _toggle()),
    "zoomIn": WaywingAction("Zoom the magnifier lens in", (_, _) async => _zoom(1)),
    "zoomOut": WaywingAction("Zoom the magnifier lens out", (_, _) async => _zoom(-1)),
  };

  Future<WaywingResponse> _toggle() async {
    if (windowManager.hasAuxiliaryLayerWindow(_windowId)) {
      _close();
      return const WaywingResponse.ok("closed");
    }
    if (_disposed) {
      return const WaywingResponse(409, "The magnifier is no longer available");
    }
    if (!ScreenCapture.available) {
      return const WaywingResponse(503, "Screen capture is not supported by the compositor");
    }
    final output = _compositor.focusedMonitor.value;
    try {
      final image = await ScreenCapture.captureImage(output: output);
      if (_disposed) {
        image.dispose();
        return const WaywingResponse(409, "The magnifier is no longer available");
      }
      if (windowManager.hasAuxiliaryLayerWindow(_windowId)) {
        image.dispose();
        return const WaywingResponse.ok("closed");
      }
      final session = MagnifierSession(
        initialZoom: config.zoom,
        initialRadius: config.radius,
        smooth: config.smooth,
        dim: config.dim,
        borderColor: config.borderColor,
      );
      final shown = windowManager.showAuxiliaryLayerWindow(
        id: _windowId,
        output: output,
        namespace: "waywing-magnifier",
        builder: (_) => MagnifierOverlay(
          image: image,
          session: session,
          onClose: _close,
        ),
      );
      if (!shown) {
        image.dispose();
        session.dispose();
        return const WaywingResponse(500, "Could not create the magnifier overlay");
      }
      _session = session;
      logger.info("Opened magnifier on output ${output ?? "default"}");
      return const WaywingResponse.ok("opened");
    } catch (error, stackTrace) {
      logger.error("Failed to open magnifier", error: error, stackTrace: stackTrace);
      return WaywingResponse(500, "Magnifier failed: $error");
    }
  }

  WaywingResponse _zoom(int direction) {
    if (!windowManager.hasAuxiliaryLayerWindow(_windowId)) {
      _session = null;
      return const WaywingResponse(400, "The magnifier is not open");
    }
    final session = _session;
    if (session == null) {
      return const WaywingResponse(500, "The magnifier session is not available");
    }
    session.adjustZoom(direction);
    return WaywingResponse.ok(session.zoom.toString());
  }

  void _close() {
    windowManager.hideAuxiliaryLayerWindow(_windowId);
    _session = null;
  }

  @override
  Widget buildWing(BuildContext context, EdgeInsets reservedSpace) {
    return Positioned.fill(
      child: IgnorePointer(child: SizedBox.shrink()),
    );
  }
}

/// Magnifier lens settings.
@Config(documentationName: "Magnifier")
mixin MagnifierConfigBase on MagnifierConfigI {
  /// Initial magnification when the lens opens, between `1` and `20`.
  static const _zoom = DoubleNumberField(defaultTo: 3, validator: _zoomValidator);

  /// Lens radius in logical pixels, between `50` and `400`.
  static const _radius = DoubleNumberField(defaultTo: 180, validator: _radiusValidator);

  /// Sample the magnified image smoothly instead of with sharp pixels.
  static const _smooth = BooleanField(defaultTo: false);

  /// Strength of a black overlay on the magnified image, from `0` to `1`.
  static const _dim = DoubleNumberField(defaultTo: 0, validator: _dimValidator);

  /// Color of the lens ring. Defaults to the theme's primary color.
  static const _borderColor = ColorField(nullable: true);
}

ValidatorResult<double> _zoomValidator(double value, Position position) {
  if (value < MagnifierSession.minZoom || value > MagnifierSession.maxZoom) {
    return ValidatorError(
      RangeValidationError<double>(
        start: MagnifierSession.minZoom,
        end: MagnifierSession.maxZoom,
        actual: value,
        position: position,
      ),
    );
  }
  return ValidatorSuccess();
}

ValidatorResult<double> _radiusValidator(double value, Position position) {
  if (value < MagnifierSession.minRadius || value > MagnifierSession.maxRadius) {
    return ValidatorError(
      RangeValidationError<double>(
        start: MagnifierSession.minRadius,
        end: MagnifierSession.maxRadius,
        actual: value,
        position: position,
      ),
    );
  }
  return ValidatorSuccess();
}

ValidatorResult<double> _dimValidator(double value, Position position) {
  if (value < 0 || value > 1) {
    return ValidatorError(
      RangeValidationError<double>(start: 0, end: 1, actual: value, position: position),
    );
  }
  return ValidatorSuccess();
}
