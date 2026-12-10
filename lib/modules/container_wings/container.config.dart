// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'container.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin ContainerConfigI {
  @ConfigDocDefault<ScreenEdge>(ScreenEdge.top)
  /// Screen edge the container is attached to.
  ScreenEdge get side;

  @ConfigDocDefault<double>(0)
  /// Position along [side]: `start`, `center`, `end`, or a number in `[-1, 1]`.
  ///
  /// For `top` and `bottom`, `start` is left and `end` is right. For `left` and
  /// `right`, `start` is top and `end` is bottom.
  double get align;

  @ConfigDocDefault<double>(0)
  /// Margin between the container and the left screen edge.
  double get marginLeft;

  @ConfigDocDefault<double>(0)
  /// Margin between the container and the right screen edge.
  double get marginRight;

  @ConfigDocDefault<double>(0)
  /// Margin between the container and the top screen edge.
  double get marginTop;

  @ConfigDocDefault<double>(0)
  /// Margin between the container and the bottom screen edge.
  double get marginBottom;

  /// Container width. When unset, the feather decides its own width.
  double? get _width;

  /// Container height. When unset, the feather decides its own height.
  double? get _height;

  @ConfigDocDefault<bool>(true)
  /// Whether to draw the container surface (background, border and shadow)
  /// around the feather. When false, only the feather is drawn.
  bool get showContainer;

  @ConfigDocDefault<bool>(true)
  /// Whether the container receives pointer input. When false, clicks and
  /// scrolls pass through to whatever is behind it.
  bool get takesInput;

  @ConfigDocDefault<double>(1)
  /// Opacity of the container and its content, from 0 to 1. A fully
  /// transparent container does not take input.
  double get opacity;

  /// Space reserved on the left edge. Defaults to the container size when attached to the left.
  double? get _exclusiveSizeLeft;

  /// Space reserved on the right edge. Defaults to the container size when attached to the right.
  double? get _exclusiveSizeRight;

  /// Space reserved on the top edge. Defaults to the container size when attached to the top.
  double? get _exclusiveSizeTop;

  /// Space reserved on the bottom edge. Defaults to the container size when attached to the bottom.
  double? get _exclusiveSizeBottom;
  List<(String, Object)> get dynamicSchemas;
}

class ContainerConfig extends ConfigBaseI
    with ContainerConfigI, ContainerConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'side': ContainerConfigBase._side,
      'align': ContainerConfigBase._align,
      'marginLeft': ContainerConfigBase._marginLeft,
      'marginRight': ContainerConfigBase._marginRight,
      'marginTop': ContainerConfigBase._marginTop,
      'marginBottom': ContainerConfigBase._marginBottom,
      'width': ContainerConfigBase.__width,
      'height': ContainerConfigBase.__height,
      'showContainer': ContainerConfigBase._showContainer,
      'takesInput': ContainerConfigBase._takesInput,
      'opacity': ContainerConfigBase._opacity,
      'exclusiveSizeLeft': ContainerConfigBase.__exclusiveSizeLeft,
      'exclusiveSizeRight': ContainerConfigBase.__exclusiveSizeRight,
      'exclusiveSizeTop': ContainerConfigBase.__exclusiveSizeTop,
      'exclusiveSizeBottom': ContainerConfigBase.__exclusiveSizeBottom,
    },
  );

  static BlockSchema get schema => LazySchema(
    blocksGetter: () => {
      ...staticSchema.blocks,
      ...ContainerConfigBase._getDynamicSchemaTables().map(
        (k, v) => MapEntry(k, v.schema),
      ),
    },
    fields: staticSchema.fields,
    validator: staticSchema.validator,
    ignoreNotInSchema: staticSchema.ignoreNotInSchema,
    canBeMissingSchemasGetter: () => <String>{
      ...staticSchema.canBeMissingSchemas,
      ...ContainerConfigBase._getDynamicSchemaTables().keys,
    },
  );

  @override
  final List<(String, Object)> dynamicSchemas;

  @override
  final ScreenEdge side;
  @override
  final double align;
  @override
  final double marginLeft;
  @override
  final double marginRight;
  @override
  final double marginTop;
  @override
  final double marginBottom;
  @override
  final double? _width;
  @override
  final double? _height;
  @override
  final bool showContainer;
  @override
  final bool takesInput;
  @override
  final double opacity;
  @override
  final double? _exclusiveSizeLeft;
  @override
  final double? _exclusiveSizeRight;
  @override
  final double? _exclusiveSizeTop;
  @override
  final double? _exclusiveSizeBottom;

  ContainerConfig({
    ScreenEdge? side,
    double? align,
    double? marginLeft,
    double? marginRight,
    double? marginTop,
    double? marginBottom,
    double? width,
    double? height,
    bool? showContainer,
    bool? takesInput,
    double? opacity,
    double? exclusiveSizeLeft,
    double? exclusiveSizeRight,
    double? exclusiveSizeTop,
    double? exclusiveSizeBottom,
    required this.dynamicSchemas,
  }) : side = side ?? ScreenEdge.top,
       align = align ?? 0,
       marginLeft = marginLeft ?? 0,
       marginRight = marginRight ?? 0,
       marginTop = marginTop ?? 0,
       marginBottom = marginBottom ?? 0,
       _width = width,
       _height = height,
       showContainer = showContainer ?? true,
       takesInput = takesInput ?? true,
       opacity = opacity ?? 1,
       _exclusiveSizeLeft = exclusiveSizeLeft,
       _exclusiveSizeRight = exclusiveSizeRight,
       _exclusiveSizeTop = exclusiveSizeTop,
       _exclusiveSizeBottom = exclusiveSizeBottom;

  factory ContainerConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );

    final dynamicSchemas = <(String, Object)>[];
    final schemas = ContainerConfigBase._getDynamicSchemaTables();

    for (final block in data.blocks) {
      final key = block.$1.value;
      if (!schemas.containsKey(key)) {
        continue;
      }
      dynamicSchemas.add((key, schemas[key]!.from(block.$2)));
    }

    return ContainerConfig(
      dynamicSchemas: dynamicSchemas,
      side: fields['side'],
      align: fields['align'],
      marginLeft: fields['marginLeft'],
      marginRight: fields['marginRight'],
      marginTop: fields['marginTop'],
      marginBottom: fields['marginBottom'],
      width: fields['width'],
      height: fields['height'],
      showContainer: fields['showContainer'],
      takesInput: fields['takesInput'],
      opacity: fields['opacity'],
      exclusiveSizeLeft: fields['exclusiveSizeLeft'],
      exclusiveSizeRight: fields['exclusiveSizeRight'],
      exclusiveSizeTop: fields['exclusiveSizeTop'],
      exclusiveSizeBottom: fields['exclusiveSizeBottom'],
    );
  }

  @override
  String toString() {
    return '''ContainerConfig(
	side = $side,
	align = $align,
	marginLeft = $marginLeft,
	marginRight = $marginRight,
	marginTop = $marginTop,
	marginBottom = $marginBottom,
	_width = $_width,
	_height = $_height,
	showContainer = $showContainer,
	takesInput = $takesInput,
	opacity = $opacity,
	_exclusiveSizeLeft = $_exclusiveSizeLeft,
	_exclusiveSizeRight = $_exclusiveSizeRight,
	_exclusiveSizeTop = $_exclusiveSizeTop,
	_exclusiveSizeBottom = $_exclusiveSizeBottom,
	dynamicSchemas = ${dynamicSchemas.toString().split("\n").join("\n\t")}
)''';
  }

  @override
  bool operator ==(covariant ContainerConfig other) {
    return side == other.side &&
        align == other.align &&
        marginLeft == other.marginLeft &&
        marginRight == other.marginRight &&
        marginTop == other.marginTop &&
        marginBottom == other.marginBottom &&
        _width == other._width &&
        _height == other._height &&
        showContainer == other.showContainer &&
        takesInput == other.takesInput &&
        opacity == other.opacity &&
        _exclusiveSizeLeft == other._exclusiveSizeLeft &&
        _exclusiveSizeRight == other._exclusiveSizeRight &&
        _exclusiveSizeTop == other._exclusiveSizeTop &&
        _exclusiveSizeBottom == other._exclusiveSizeBottom &&
        configListEqual(dynamicSchemas, other.dynamicSchemas);
  }

  @override
  int get hashCode => Object.hashAll([
    side,
    align,
    marginLeft,
    marginRight,
    marginTop,
    marginBottom,
    _width,
    _height,
    showContainer,
    takesInput,
    opacity,
    _exclusiveSizeLeft,
    _exclusiveSizeRight,
    _exclusiveSizeTop,
    _exclusiveSizeBottom,
    dynamicSchemas,
  ]);
}
