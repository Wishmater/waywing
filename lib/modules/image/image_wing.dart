import "dart:io";
import "dart:ui" show ImageFilter, clampDouble;

import "package:config/config.dart";
import "package:config_gen/config_gen.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:motor/motor.dart";
import "package:waywing/core/config.dart";
import "package:waywing/core/feather.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/core/service_registry.dart";
import "package:waywing/core/wing.dart";
import "package:waywing/services/compositors/compositor.dart";
import "package:waywing/util/config_fields.dart";
import "package:waywing/util/derived_value_notifier.dart";
import "package:waywing/util/window_utils.dart";
import "package:waywing/widgets/winged_widgets/winged_container.dart";

part "image_wing.config.dart";

class ImageWing extends Wing<ImageConfig> {
  ImageWing._();

  late final CompositorService _compositor;

  static void registerFeather(RegisterFeatherCallback<ImageWing, ImageConfig> registerFeather) {
    registerFeather(
      "Image",
      FeatherRegistration(
        constructor: ImageWing._,
        schemaBuilder: () => ImageConfig.schema,
        configBuilder: ImageConfig.fromBlock,
      ),
    );
  }

  @override
  String get name => "Image";

  @override
  late final ValueListenable<List<FeatherComponent>> components = DummyValueNotifier([component]);

  late final component = FeatherComponent(
    wantsContainer: false,
    isPopoverEnabled: DummyValueNotifier(false),
    buildIndicators: (context, popover) => [_buildImage(context, followsMonitorFocus: false)],
    buildPopover: (context) => _buildImage(context, followsMonitorFocus: false),
  );

  @override
  Future<void> init(BuildContext context) async {
    _compositor = await serviceRegistry.requestService<CompositorService>(this);
    _warnIfMissing();
  }

  @override
  void onConfigUpdated(ImageConfig oldConfig) => _warnIfMissing();

  void _warnIfMissing() {
    if (!File(config.path).existsSync()) {
      logger.warning("Image file not found: ${config.path}");
    }
  }

  @override
  Widget buildWing(BuildContext context, EdgeInsets rerservedSpace) {
    return Positioned.fill(
      child: IgnorePointer(child: _buildImage(context, followsMonitorFocus: true)),
    );
  }

  Widget _buildImage(BuildContext context, {required bool followsMonitorFocus}) {
    if (followsMonitorFocus) {
      return _monitorFocusImage(monitor ?? _viewOutput(context));
    }
    // Nested images follow the focus of the container that hosts them.
    final focusNode = WingedContainerFocus.maybeOf(context);
    if (focusNode != null) {
      return ListenableBuilder(
        listenable: focusNode,
        builder: (context, _) => _layoutImage(focusNode.hasFocus),
      );
    }
    // Without a container, fall back to the monitor this surface is on.
    return _monitorFocusImage(_viewOutput(context));
  }

  Widget _monitorFocusImage(String? output) {
    return ValueListenableBuilder(
      valueListenable: _compositor.focusedMonitor,
      builder: (context, focusedMonitor, _) => _layoutImage(output != null && focusedMonitor == output),
    );
  }

  String? _viewOutput(BuildContext context) {
    final viewId = View.of(context).viewId;
    return windowManager.outputForViewId(viewId);
  }

  Widget _layoutImage(bool focused) {
    final opacity = focused ? config.opacity : config.unfocusedOpacity ?? config.opacity;
    final dim = focused ? config.dim : config.unfocusedDim ?? config.dim;
    final blur = focused ? config.blur : config.unfocusedBlur ?? config.blur;
    final motion = mainConfig.motions.standard.effects.normal;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: constraints.hasBoundedWidth ? constraints.maxWidth : null,
          height: constraints.hasBoundedHeight ? constraints.maxHeight : null,
          child: SingleMotionBuilder(
            value: opacity,
            motion: motion,
            builder: (context, opacity, child) => Opacity(
              opacity: clampDouble(opacity, 0, 1),
              child: child!,
            ),
            child: SingleMotionBuilder(
              value: dim,
              motion: motion,
              builder: (context, dim, child) => ColorFiltered(
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: clampDouble(dim, 0, 1)),
                  BlendMode.srcATop,
                ),
                child: child!,
              ),
              child: SingleMotionBuilder(
                value: blur,
                motion: motion,
                builder: (context, blur, child) {
                  final sigma = clampDouble(blur, 0, double.infinity);
                  return ImageFiltered(
                    enabled: sigma > 0,
                    imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                    child: child!,
                  );
                },
                child: RepaintBoundary(
                  child: Image.file(
                    File(config.path),
                    fit: config.fit,
                    alignment: config.alignment,
                    errorBuilder: (context, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// An image that fills the space it is placed in.
@Config(documentationName: "Image")
mixin ImageConfigBase on ImageConfigI {
  /// Path to the image file. Use an absolute path.
  static const _path = StringField();

  /// How the image fits the available space.
  static const _fit = EnumField(BoxFit.values, defaultTo: BoxFit.cover);

  /// How the image is aligned inside the available space.
  static const _alignment = AlignmentField(defaultTo: Alignment.center);

  /// Opacity of the image, from `0` (invisible) to `1` (fully opaque).
  static const _opacity = DoubleNumberField(defaultTo: 1, validator: _unitInterval);

  /// Strength of a black overlay painted over the image, from `0` to `1`.
  static const _dim = DoubleNumberField(defaultTo: 0, validator: _unitInterval);

  /// Gaussian blur sigma in logical pixels. `0` disables the blur.
  static const _blur = DoubleNumberField(defaultTo: 0, validator: _nonNegative);

  /// Opacity when the image is not focused. Defaults to `opacity`.
  static const _unfocusedOpacity = DoubleNumberField(nullable: true, validator: _unitInterval);

  /// Dim when the image is not focused. Defaults to `dim`.
  static const _unfocusedDim = DoubleNumberField(nullable: true, validator: _unitInterval);

  /// Blur when the image is not focused. Defaults to `blur`.
  static const _unfocusedBlur = DoubleNumberField(nullable: true, validator: _nonNegative);
}

ValidatorResult<double> _unitInterval(double value, Position position) {
  if (value < 0 || value > 1) {
    return ValidatorError(
      RangeValidationError<double>(start: 0, end: 1, actual: value, position: position),
    );
  }
  return ValidatorSuccess();
}

ValidatorResult<double> _nonNegative(double value, Position position) {
  if (value < 0) {
    return ValidatorError(
      RangeValidationError<double>(start: 0, end: double.infinity, actual: value, position: position),
    );
  }
  return ValidatorSuccess();
}
