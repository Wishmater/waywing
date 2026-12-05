// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'bar_config.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin BarConfigI {
  @ConfigDocDefault<ScreenEdge>(ScreenEdge.bottom)
  /// Screen edge where the bar is anchored.
  ScreenEdge get side;

  @ConfigDocDefault<int>(30)
  /// Bar thickness in logical pixels.
  int get size;

  @ConfigDocDefault<double>(0)
  /// Margin between the bar and the left screen edge.
  double get marginLeft;

  @ConfigDocDefault<double>(0)
  /// Margin between the bar and the right screen edge.
  double get marginRight;

  @ConfigDocDefault<double>(0)
  /// Margin between the bar and the top screen edge.
  double get marginTop;

  @ConfigDocDefault<double>(0)
  /// Margin between the bar and the bottom screen edge.
  double get marginBottom;

  /// Space reserved on the left edge. Defaults to the bar size when the bar is on the left.
  double? get _exclusiveSizeLeft;

  /// Space reserved on the right edge. Defaults to the bar size when the bar is on the right.
  double? get _exclusiveSizeRight;

  /// Space reserved on the top edge. Defaults to the bar size when the bar is on the top.
  double? get _exclusiveSizeTop;

  /// Space reserved on the bottom edge. Defaults to the bar size when the bar is on the bottom.
  double? get _exclusiveSizeBottom;

  @ConfigDocDefault<BarContainerType>(BarContainerType.full)
  /// How the bar draws its background: `full`, `section`, `button`, or `none`.
  BarContainerType get containerType;

  /// Corner radius for the bar container. Defaults to `theme.containerRounding`.
  double? get _rounding;

  /// Shadow strength multiplier for the bar. Defaults to `1`.
  double? get _shadows;

  /// Minimum size of bar indicators. Defaults to the bar size.
  double? get _indicatorMinSize;

  /// Padding between indicators and the bar edge. Defaults to `size / 8`.
  double? get _indicatorPadding;
  List<(String, Object)> get dynamicSchemas;
}

class BarConfig extends ConfigBaseI with BarConfigI, BarConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'side': BarConfigBase._side,
      'size': BarConfigBase._size,
      'marginLeft': BarConfigBase._marginLeft,
      'marginRight': BarConfigBase._marginRight,
      'marginTop': BarConfigBase._marginTop,
      'marginBottom': BarConfigBase._marginBottom,
      'exclusiveSizeLeft': BarConfigBase.__exclusiveSizeLeft,
      'exclusiveSizeRight': BarConfigBase.__exclusiveSizeRight,
      'exclusiveSizeTop': BarConfigBase.__exclusiveSizeTop,
      'exclusiveSizeBottom': BarConfigBase.__exclusiveSizeBottom,
      'containerType': BarConfigBase._containerType,
      'rounding': BarConfigBase.__rounding,
      'shadows': BarConfigBase.__shadows,
      'indicatorMinSize': BarConfigBase.__indicatorMinSize,
      'indicatorPadding': BarConfigBase.__indicatorPadding,
    },
  );

  static BlockSchema get schema => LazySchema(
    blocksGetter: () => {
      ...staticSchema.blocks,
      ...BarConfigBase._getDynamicSchemaTables().map(
        (k, v) => MapEntry(k, v.schema),
      ),
    },
    fields: staticSchema.fields,
    validator: staticSchema.validator,
    ignoreNotInSchema: staticSchema.ignoreNotInSchema,
    canBeMissingSchemasGetter: () => <String>{
      ...staticSchema.canBeMissingSchemas,
      ...BarConfigBase._getDynamicSchemaTables().keys,
    },
  );

  @override
  final List<(String, Object)> dynamicSchemas;

  @override
  final ScreenEdge side;
  @override
  final int size;
  @override
  final double marginLeft;
  @override
  final double marginRight;
  @override
  final double marginTop;
  @override
  final double marginBottom;
  @override
  final double? _exclusiveSizeLeft;
  @override
  final double? _exclusiveSizeRight;
  @override
  final double? _exclusiveSizeTop;
  @override
  final double? _exclusiveSizeBottom;
  @override
  final BarContainerType containerType;
  @override
  final double? _rounding;
  @override
  final double? _shadows;
  @override
  final double? _indicatorMinSize;
  @override
  final double? _indicatorPadding;

  BarConfig({
    ScreenEdge? side,
    int? size,
    double? marginLeft,
    double? marginRight,
    double? marginTop,
    double? marginBottom,
    double? exclusiveSizeLeft,
    double? exclusiveSizeRight,
    double? exclusiveSizeTop,
    double? exclusiveSizeBottom,
    BarContainerType? containerType,
    double? rounding,
    double? shadows,
    double? indicatorMinSize,
    double? indicatorPadding,
    required this.dynamicSchemas,
  }) : side = side ?? ScreenEdge.bottom,
       size = size ?? 30,
       marginLeft = marginLeft ?? 0,
       marginRight = marginRight ?? 0,
       marginTop = marginTop ?? 0,
       marginBottom = marginBottom ?? 0,
       _exclusiveSizeLeft = exclusiveSizeLeft,
       _exclusiveSizeRight = exclusiveSizeRight,
       _exclusiveSizeTop = exclusiveSizeTop,
       _exclusiveSizeBottom = exclusiveSizeBottom,
       containerType = containerType ?? BarContainerType.full,
       _rounding = rounding,
       _shadows = shadows,
       _indicatorMinSize = indicatorMinSize,
       _indicatorPadding = indicatorPadding;

  factory BarConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );

    final dynamicSchemas = <(String, Object)>[];
    final schemas = BarConfigBase._getDynamicSchemaTables();

    for (final block in data.blocks) {
      final key = block.$1.value;
      if (!schemas.containsKey(key)) {
        continue;
      }
      dynamicSchemas.add((key, schemas[key]!.from(block.$2)));
    }

    return BarConfig(
      dynamicSchemas: dynamicSchemas,
      side: fields['side'],
      size: fields['size'],
      marginLeft: fields['marginLeft'],
      marginRight: fields['marginRight'],
      marginTop: fields['marginTop'],
      marginBottom: fields['marginBottom'],
      exclusiveSizeLeft: fields['exclusiveSizeLeft'],
      exclusiveSizeRight: fields['exclusiveSizeRight'],
      exclusiveSizeTop: fields['exclusiveSizeTop'],
      exclusiveSizeBottom: fields['exclusiveSizeBottom'],
      containerType: fields['containerType'],
      rounding: fields['rounding'],
      shadows: fields['shadows'],
      indicatorMinSize: fields['indicatorMinSize'],
      indicatorPadding: fields['indicatorPadding'],
    );
  }

  @override
  String toString() {
    return '''BarConfig(
	side = $side,
	size = $size,
	marginLeft = $marginLeft,
	marginRight = $marginRight,
	marginTop = $marginTop,
	marginBottom = $marginBottom,
	_exclusiveSizeLeft = $_exclusiveSizeLeft,
	_exclusiveSizeRight = $_exclusiveSizeRight,
	_exclusiveSizeTop = $_exclusiveSizeTop,
	_exclusiveSizeBottom = $_exclusiveSizeBottom,
	containerType = $containerType,
	_rounding = $_rounding,
	_shadows = $_shadows,
	_indicatorMinSize = $_indicatorMinSize,
	_indicatorPadding = $_indicatorPadding,
	dynamicSchemas = ${dynamicSchemas.toString().split("\n").join("\n\t")}
)''';
  }

  @override
  bool operator ==(covariant BarConfig other) {
    return side == other.side &&
        size == other.size &&
        marginLeft == other.marginLeft &&
        marginRight == other.marginRight &&
        marginTop == other.marginTop &&
        marginBottom == other.marginBottom &&
        _exclusiveSizeLeft == other._exclusiveSizeLeft &&
        _exclusiveSizeRight == other._exclusiveSizeRight &&
        _exclusiveSizeTop == other._exclusiveSizeTop &&
        _exclusiveSizeBottom == other._exclusiveSizeBottom &&
        containerType == other.containerType &&
        _rounding == other._rounding &&
        _shadows == other._shadows &&
        _indicatorMinSize == other._indicatorMinSize &&
        _indicatorPadding == other._indicatorPadding &&
        configListEqual(dynamicSchemas, other.dynamicSchemas);
  }

  @override
  int get hashCode => Object.hashAll([
    side,
    size,
    marginLeft,
    marginRight,
    marginTop,
    marginBottom,
    _exclusiveSizeLeft,
    _exclusiveSizeRight,
    _exclusiveSizeTop,
    _exclusiveSizeBottom,
    containerType,
    _rounding,
    _shadows,
    _indicatorMinSize,
    _indicatorPadding,
    dynamicSchemas,
  ]);
}

mixin BarFeathersContainerI {
  List<(String, Object)> get dynamicSchemas;
}

class BarFeathersContainer extends ConfigBaseI
    with BarFeathersContainerI, BarFeathersContainerBase {
  static const BlockSchema staticSchema = BlockSchema(fields: {});

  static BlockSchema get schema => LazySchema(
    blocksGetter: () => {
      ...staticSchema.blocks,
      ...BarFeathersContainerBase._getDynamicSchemaTables().map(
        (k, v) => MapEntry(k, v.schema),
      ),
    },
    fields: staticSchema.fields,
    validator: staticSchema.validator,
    ignoreNotInSchema: staticSchema.ignoreNotInSchema,
    canBeMissingSchemasGetter: () => <String>{
      ...staticSchema.canBeMissingSchemas,
      ...BarFeathersContainerBase._getDynamicSchemaTables().keys,
    },
  );

  @override
  final List<(String, Object)> dynamicSchemas;

  BarFeathersContainer({required this.dynamicSchemas});

  factory BarFeathersContainer.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );

    final dynamicSchemas = <(String, Object)>[];
    final schemas = BarFeathersContainerBase._getDynamicSchemaTables();

    for (final block in data.blocks) {
      final key = block.$1.value;
      if (!schemas.containsKey(key)) {
        continue;
      }
      dynamicSchemas.add((key, schemas[key]!.from(block.$2)));
    }

    return BarFeathersContainer(dynamicSchemas: dynamicSchemas);
  }

  @override
  String toString() {
    return '''BarFeathersContainer(
	dynamicSchemas = ${dynamicSchemas.toString().split("\n").join("\n\t")}
)''';
  }

  @override
  bool operator ==(covariant BarFeathersContainer other) {
    return configListEqual(dynamicSchemas, other.dynamicSchemas);
  }

  @override
  int get hashCode => Object.hashAll([dynamicSchemas]);
}
