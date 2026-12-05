import "package:config/config.dart";
import "package:config_gen/config_gen.dart";
import "package:dartx/dartx_io.dart";
import "package:flutter/painting.dart";
import "package:waywing/core/config.dart";
import "package:waywing/core/feather.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/core/screen_edge.dart";

part "bar_config.config.dart";

/// A bar wing that lays out feathers along one screen edge.
@Config(documentationName: "Bar")
mixin BarConfigBase on BarConfigI {
  //===========================================================================
  // Positioning / sizing
  //===========================================================================

  // TODO: 2 these two should probably not have a default (force the user to set them)
  /// Screen edge where the bar is anchored.
  static const _side = EnumField(ScreenEdge.values, defaultTo: ScreenEdge.bottom);

  /// Bar thickness in logical pixels.
  static const _size = IntegerNumberField(defaultTo: 30); // in pixels

  // in flutter DIP, maybe also make in pixels so it's consistent ??? is it the same ???
  /// Margin between the bar and the left screen edge.
  static const _marginLeft = DoubleNumberField(defaultTo: 0);

  /// Margin between the bar and the right screen edge.
  static const _marginRight = DoubleNumberField(defaultTo: 0);

  /// Margin between the bar and the top screen edge.
  static const _marginTop = DoubleNumberField(defaultTo: 0);

  /// Margin between the bar and the bottom screen edge.
  static const _marginBottom = DoubleNumberField(defaultTo: 0);
  late final EdgeInsets margin = EdgeInsets.fromLTRB(marginLeft, marginTop, marginRight, marginBottom);

  // Derived
  late final bool isVertical = side == ScreenEdge.left || side == ScreenEdge.right;
  // TODO: 3 validate that mainSize is not <=0 after deducting margins
  // TODO: 3 validate that you can't add margin on sides that conflict with barSide selected

  //===========================================================================
  // Exclusive size
  //===========================================================================

  /// Space reserved on the left edge. Defaults to the bar size when the bar is on the left.
  static const __exclusiveSizeLeft = DoubleNumberField(nullable: true);

  double get exclusiveSizeLeft =>
      _exclusiveSizeLeft ?? //
      (side == ScreenEdge.left ? size.toDouble() + marginLeft + mainConfig.theme.inactiveBorderSize : 0);

  /// Space reserved on the right edge. Defaults to the bar size when the bar is on the right.
  static const __exclusiveSizeRight = DoubleNumberField(nullable: true);

  double get exclusiveSizeRight =>
      _exclusiveSizeRight ?? //
      (side == ScreenEdge.right ? size.toDouble() + marginRight + mainConfig.theme.inactiveBorderSize : 0);

  /// Space reserved on the top edge. Defaults to the bar size when the bar is on the top.
  static const __exclusiveSizeTop = DoubleNumberField(nullable: true);

  double get exclusiveSizeTop =>
      _exclusiveSizeTop ?? //
      (side == ScreenEdge.top ? size.toDouble() + marginTop + mainConfig.theme.inactiveBorderSize : 0);

  /// Space reserved on the bottom edge. Defaults to the bar size when the bar is on the bottom.
  static const __exclusiveSizeBottom = DoubleNumberField(nullable: true);

  double get exclusiveSizeBottom =>
      _exclusiveSizeBottom ?? //
      (side == ScreenEdge.bottom ? size.toDouble() + marginBottom + mainConfig.theme.inactiveBorderSize : 0);

  // Note (add to readme when it exists): explicitly set exclusiveSice will have priority over Bar size.
  // Set exclusiveSize to zero on same side bar is on to remove autoExclusiveSize on Bar.
  double? getExclusiveSizeForSide(ScreenEdge side) {
    return switch (side) {
      ScreenEdge.left => exclusiveSizeLeft,
      ScreenEdge.right => exclusiveSizeRight,
      ScreenEdge.top => exclusiveSizeTop,
      ScreenEdge.bottom => exclusiveSizeBottom,
    };
  }

  //===========================================================================
  // Style
  //===========================================================================

  /// How the bar draws its background: `full`, `section`, `button`, or `none`.
  static const _containerType = EnumField(BarContainerType.values, defaultTo: BarContainerType.full);

  // in flutter DIP, maybe also make in pixels so it's consistent ??? is it the same ???
  /// Corner radius for the bar container. Defaults to `theme.containerRounding`.
  static const __rounding = DoubleNumberField(nullable: true);

  double get rounding => _rounding ?? mainConfig.theme.containerRounding;
  // TODO: 3 do we want to expose different rounding values for each corner? or at least horizontal/vertical?

  /// Shadow strength multiplier for the bar. Defaults to `1`.
  static const __shadows = DoubleNumberField(nullable: true);

  double get shadows => _shadows ?? 1; // mainConfig.theme.shadows;

  // Derived

  //===========================================================================
  // Feathers (components)
  //===========================================================================

  /// Minimum size of bar indicators. Defaults to the bar size.
  static const __indicatorMinSize = DoubleNumberField(nullable: true); // defaults to barSize

  double get indicatorMinSize => _indicatorMinSize ?? size.toDouble();

  /// Padding between indicators and the bar edge. Defaults to `size / 8`.
  static const __indicatorPadding = DoubleNumberField(nullable: true); // defaults to a fraction of barSize

  double get indicatorPadding => _indicatorPadding ?? size / 8;

  // TODO: 3 validate that at least one feather is added to one of the lists

  // TODO: 3 validate none of these are added several times
  static Map<String, ({BlockSchema schema, dynamic Function(BlockData) from})> _getDynamicSchemaTables() => {
    "Start": (schema: BarFeathersContainer.schema, from: BarFeathersContainer.fromBlock),
    "Center": (schema: BarFeathersContainer.schema, from: BarFeathersContainer.fromBlock),
    "End": (schema: BarFeathersContainer.schema, from: BarFeathersContainer.fromBlock),
  };

  BarFeathersContainer? get start =>
      dynamicSchemas.firstOrNullWhere((e) => e.$1 == "Start")?.$2 as BarFeathersContainer?;
  BarFeathersContainer? get center =>
      dynamicSchemas.firstOrNullWhere((e) => e.$1 == "Center")?.$2 as BarFeathersContainer?;
  BarFeathersContainer? get end => dynamicSchemas.firstOrNullWhere((e) => e.$1 == "End")?.$2 as BarFeathersContainer?;
}

/// Feather lists for the `Start`, `Center`, and `End` sections of a bar.
@Config(documentationName: "Bar Start / Center / End")
mixin BarFeathersContainerBase on BarFeathersContainerI {
  static Map<String, ({BlockSchema schema, dynamic Function(BlockData) from})> _getDynamicSchemaTables() =>
      featherRegistry.getDynamicFeathersSchemas();

  List<(String, Object)> get rawFeathers => dynamicSchemas;

  List<T> getFeatherInstances<T extends Feather>(String uniqueIdPrefix) {
    return getFeatherInstancesStatic<T>(rawFeathers, uniqueIdPrefix);
  }
}

enum BarContainerType {
  full,
  section,
  button,
  none,
}
