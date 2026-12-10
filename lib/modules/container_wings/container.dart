import "package:config/config.dart";
import "package:config_gen/config_gen.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:fz_icons/fz_icons.dart";
import "package:fz_shapes/fz_shapes.dart";
import "package:waywing/core/config.dart";
import "package:waywing/core/feather.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/core/screen_edge.dart";
import "package:waywing/core/wing.dart";
import "package:waywing/util/config_fields.dart";
import "package:waywing/util/derived_value_notifier.dart";
import "package:waywing/widgets/input_region.dart";
import "package:waywing/widgets/winged_widgets/winged_container.dart";

part "container.config.dart";

/// A container attached to a screen edge that displays a single feather.
class ContainerWing extends Wing<ContainerConfig> {
  ContainerWing._();

  static void registerFeather(RegisterFeatherCallback<ContainerWing, ContainerConfig> registerFeather) {
    registerFeather(
      "Container",
      FeatherRegistration<ContainerWing, ContainerConfig>(
        constructor: ContainerWing._,
        schemaBuilder: () => ContainerConfig.schema,
        configBuilder: ContainerConfig.fromBlock,
      ),
    );
  }

  @override
  String get name => "Container";

  late Feather? feather = _getFeather();

  Feather? _getFeather() {
    if (config.dynamicSchemas.isEmpty) return null;
    return config.getFeatherInstance(uniqueId);
  }

  @override
  List<Feather> getFeathers() {
    final feather = this.feather;
    return feather == null ? [] : [feather];
  }

  @override
  Future<void> init(BuildContext context) async => _warnIfInvalidFeatherCount();

  @override
  void onConfigUpdated(ContainerConfig oldConfig) {
    feather = _getFeather();
    _exclusiveSize.manualNotifyListeners();
    _warnedMissingPopover = false;
    _warnIfInvalidFeatherCount();
  }

  void _warnIfInvalidFeatherCount() {
    final count = config.dynamicSchemas.length;
    if (count == 0) {
      logger.warning("Container on monitor $monitor has nothing inside it. Add a feather to it, for example 'Clock'.");
    } else if (count > 1) {
      logger.warning(
        "Container on monitor $monitor has $count feathers inside it, but only the first one "
        "(${config.feather.$1}) will be displayed. Remove the extra feathers or split them into several Containers.",
      );
    }
  }

  @override
  ValueListenable<EdgeInsets> get exclusiveSize => _exclusiveSize;
  late final LazyManualValueNotifier<EdgeInsets> _exclusiveSize = LazyManualValueNotifier(_getExclusiveSize);
  EdgeInsets _getExclusiveSize() => EdgeInsets.fromLTRB(
    config.exclusiveSizeLeft,
    config.exclusiveSizeTop,
    config.exclusiveSizeRight,
    config.exclusiveSizeBottom,
  );

  bool _warnedMissingPopover = false;

  @override
  Widget buildWing(BuildContext context, EdgeInsets rerservedSpace) {
    final feather = this.feather;
    if (feather == null) return SizedBox.shrink();
    Widget container = SizedBox(
      width: config.width,
      height: config.height,
      child: _buildContent(context, feather),
    );
    if (config.opacity < 1) {
      container = Opacity(opacity: config.opacity, child: container);
    }
    if (!config.effectiveTakesInput) {
      container = IgnorePointer(child: container);
    }
    return Positioned.fill(
      child: Padding(
        padding: config.margin + rerservedSpace,
        child: Align(
          alignment: config.alignment,
          child: container,
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Feather feather) {
    return FutureBuilder(
      future: featherRegistry.awaitInitialization(feather),
      builder: (context, snapshot) {
        Widget content;
        if (snapshot.hasError) {
          content = Padding(
            padding: const EdgeInsets.all(16),
            child: FzIcon(
              flutterIcon: Symbols.error,
              color: mainConfig.theme.errorColor,
            ),
          );
        } else if (snapshot.connectionState != ConnectionState.done) {
          content = Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox.square(
              dimension: 32,
              child: CircularProgressIndicator(),
            ),
          );
        } else {
          content = ValueListenableBuilder(
            valueListenable: feather.components,
            builder: (context, components, _) {
              final buildPopover = components.isEmpty ? null : components.first.buildPopover;
              if (buildPopover == null) {
                _warnIfNothingWillRender(feather.name);
                return SizedBox.shrink();
              }
              return buildPopover(context);
            },
          );
        }
        return _buildDecorated(context, content);
      },
    );
  }

  Widget _buildDecorated(BuildContext context, Widget content) {
    final takesInput = config.effectiveTakesInput;
    if (!config.showContainer) {
      return takesInput ? InputRegion(child: content) : content;
    }
    return WingedContainer(
      elevation: 3.5,
      shadowOffset: config.shadowOffset,
      clipBehavior: Clip.hardEdge,
      addInputRegion: takesInput,
      shape: ExternalRoundedCornersBorder(
        borderRadius: BorderRadius.all(Radius.circular(mainConfig.theme.containerRounding)),
      ),
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      child: content,
    );
  }

  void _warnIfNothingWillRender(String featherName) {
    if (_warnedMissingPopover) return;
    _warnedMissingPopover = true;
    logger.warning(
      "Container on monitor $monitor is configured with '$featherName', but that feather "
      "does not provide a popover, so the container will render nothing. "
      "Only feathers with a popover can be displayed inside a Container.",
    );
  }
}

/// A wing that attaches a single feather's popover to a screen edge.
@Config(documentationName: "Container")
mixin ContainerConfigBase on ContainerConfigI {
  //===========================================================================
  // Positioning / sizing
  //===========================================================================

  /// Screen edge the container is attached to.
  static const _side = EnumField(ScreenEdge.values, defaultTo: ScreenEdge.top);

  /// Position along [side]: `start`, `center`, `end`, or a number in `[-1, 1]`.
  ///
  /// For `top` and `bottom`, `start` is left and `end` is right. For `left` and
  /// `right`, `start` is top and `end` is bottom.
  static const _align = AxisAlignField(defaultTo: 0);

  /// Margin between the container and the left screen edge.
  static const _marginLeft = DoubleNumberField(defaultTo: 0);

  /// Margin between the container and the right screen edge.
  static const _marginRight = DoubleNumberField(defaultTo: 0);

  /// Margin between the container and the top screen edge.
  static const _marginTop = DoubleNumberField(defaultTo: 0);

  /// Margin between the container and the bottom screen edge.
  static const _marginBottom = DoubleNumberField(defaultTo: 0);
  late final EdgeInsets margin = EdgeInsets.fromLTRB(marginLeft, marginTop, marginRight, marginBottom);

  /// Container width. When unset, the feather decides its own width.
  static const __width = DoubleNumberField(nullable: true);

  /// Container height. When unset, the feather decides its own height.
  static const __height = DoubleNumberField(nullable: true);

  double? get width => _width;
  double? get height => _height;

  /// Alignment of the container inside the screen, derived from [side] and [align].
  Alignment get alignment => switch (side) {
    ScreenEdge.top => Alignment(align, -1),
    ScreenEdge.bottom => Alignment(align, 1),
    ScreenEdge.left => Alignment(-1, align),
    ScreenEdge.right => Alignment(1, align),
  };

  /// Shadow direction, pointing away from the edge the container is attached to.
  Offset get shadowOffset => switch (side) {
    ScreenEdge.top => const Offset(0.66, 1),
    ScreenEdge.right => const Offset(-1, 0.66),
    ScreenEdge.bottom => const Offset(0.66, -1),
    ScreenEdge.left => const Offset(1, 0.66),
  };

  //===========================================================================
  // Appearance / input
  //===========================================================================

  /// Whether to draw the container surface (background, border and shadow)
  /// around the feather. When false, only the feather is drawn.
  static const _showContainer = BooleanField(defaultTo: true);

  /// Whether the container receives pointer input. When false, clicks and
  /// scrolls pass through to whatever is behind it.
  static const _takesInput = BooleanField(defaultTo: true);

  /// Opacity of the container and its content, from 0 to 1. A fully
  /// transparent container does not take input.
  static const _opacity = DoubleNumberField(defaultTo: 1, validator: _opacityValidator);

  /// [takesInput], but a fully transparent container must not block clicks
  /// while invisible.
  bool get effectiveTakesInput => takesInput && opacity > 0;

  //===========================================================================
  // Exclusive size
  //===========================================================================

  /// Space reserved on the left edge. Defaults to the container size when attached to the left.
  static const __exclusiveSizeLeft = DoubleNumberField(nullable: true);

  double get exclusiveSizeLeft => _exclusiveSizeLeft ?? (side == ScreenEdge.left ? _autoExclusiveSize : 0);

  /// Space reserved on the right edge. Defaults to the container size when attached to the right.
  static const __exclusiveSizeRight = DoubleNumberField(nullable: true);

  double get exclusiveSizeRight => _exclusiveSizeRight ?? (side == ScreenEdge.right ? _autoExclusiveSize : 0);

  /// Space reserved on the top edge. Defaults to the container size when attached to the top.
  static const __exclusiveSizeTop = DoubleNumberField(nullable: true);

  double get exclusiveSizeTop => _exclusiveSizeTop ?? (side == ScreenEdge.top ? _autoExclusiveSize : 0);

  /// Space reserved on the bottom edge. Defaults to the container size when attached to the bottom.
  static const __exclusiveSizeBottom = DoubleNumberField(nullable: true);

  double get exclusiveSizeBottom => _exclusiveSizeBottom ?? (side == ScreenEdge.bottom ? _autoExclusiveSize : 0);

  /// Only the side the container is attached to reserves space. The size along
  /// that axis is unknown while the feather sizes itself, so nothing is
  /// reserved unless [width] or [height] is set (or an `exclusiveSize` override).
  double get _autoExclusiveSize {
    final thickness = switch (side) {
      ScreenEdge.top || ScreenEdge.bottom => height,
      ScreenEdge.left || ScreenEdge.right => width,
    };
    if (thickness == null) return 0;
    final margin = switch (side) {
      ScreenEdge.top => marginTop,
      ScreenEdge.right => marginRight,
      ScreenEdge.bottom => marginBottom,
      ScreenEdge.left => marginLeft,
    };
    return margin + thickness + mainConfig.theme.inactiveBorderSize;
  }

  //===========================================================================
  // Feather
  //===========================================================================

  static Map<String, ({BlockSchema schema, dynamic Function(BlockData) from})> _getDynamicSchemaTables() =>
      featherRegistry.getDynamicFeathersSchemas();

  (String, Object) get feather => dynamicSchemas.first;

  T getFeatherInstance<T extends Feather>(String uniqueIdPrefix) {
    return getFeatherInstancesStatic<T>([feather], uniqueIdPrefix).first;
  }
}

ValidatorResult<double> _opacityValidator(double value, Position position) {
  if (value < 0 || value > 1) {
    return ValidatorError(
      RangeValidationError<double>(start: 0, end: 1, actual: value, position: position),
    );
  }
  return ValidatorSuccess();
}
