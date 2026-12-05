// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'modal.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin ModalConfigI {
  @ConfigDocDefault<MyColor>(MyColor(0x8A000000))
  /// Color of the backdrop behind the modal.
  MyColor get barrierColor;

  @ConfigDocDefault<bool>(true)
  /// Whether clicking the backdrop closes the modal. Currently not implemented.
  bool get barrierDismissible;

  /// Maximum modal width.
  double? get maxWidth;

  /// Maximum modal height.
  double? get maxHeight;
  List<(String, Object)> get dynamicSchemas;
}

class ModalConfig extends ConfigBaseI with ModalConfigI, ModalConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'barrierColor': ModalConfigBase._barrierColor,
      'barrierDismissible': ModalConfigBase._barrierDismissible,
      'maxWidth': ModalConfigBase._maxWidth,
      'maxHeight': ModalConfigBase._maxHeight,
    },
  );

  static BlockSchema get schema => LazySchema(
    blocksGetter: () => {
      ...staticSchema.blocks,
      ...ModalConfigBase._getDynamicSchemaTables().map(
        (k, v) => MapEntry(k, v.schema),
      ),
    },
    fields: staticSchema.fields,
    validator: staticSchema.validator,
    ignoreNotInSchema: staticSchema.ignoreNotInSchema,
    canBeMissingSchemasGetter: () => <String>{
      ...staticSchema.canBeMissingSchemas,
      ...ModalConfigBase._getDynamicSchemaTables().keys,
    },
  );

  @override
  final List<(String, Object)> dynamicSchemas;

  @override
  final MyColor barrierColor;
  @override
  final bool barrierDismissible;
  @override
  final double? maxWidth;
  @override
  final double? maxHeight;

  ModalConfig({
    MyColor? barrierColor,
    bool? barrierDismissible,
    this.maxWidth,
    this.maxHeight,
    required this.dynamicSchemas,
  }) : barrierColor = barrierColor ?? MyColor(0x8A000000),
       barrierDismissible = barrierDismissible ?? true;

  factory ModalConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );

    final dynamicSchemas = <(String, Object)>[];
    final schemas = ModalConfigBase._getDynamicSchemaTables();

    for (final block in data.blocks) {
      final key = block.$1.value;
      if (!schemas.containsKey(key)) {
        continue;
      }
      dynamicSchemas.add((key, schemas[key]!.from(block.$2)));
    }

    return ModalConfig(
      dynamicSchemas: dynamicSchemas,
      barrierColor: fields['barrierColor'],
      barrierDismissible: fields['barrierDismissible'],
      maxWidth: fields['maxWidth'],
      maxHeight: fields['maxHeight'],
    );
  }

  @override
  String toString() {
    return '''ModalConfig(
	barrierColor = $barrierColor,
	barrierDismissible = $barrierDismissible,
	maxWidth = $maxWidth,
	maxHeight = $maxHeight,
	dynamicSchemas = ${dynamicSchemas.toString().split("\n").join("\n\t")}
)''';
  }

  @override
  bool operator ==(covariant ModalConfig other) {
    return barrierColor == other.barrierColor &&
        barrierDismissible == other.barrierDismissible &&
        maxWidth == other.maxWidth &&
        maxHeight == other.maxHeight &&
        configListEqual(dynamicSchemas, other.dynamicSchemas);
  }

  @override
  int get hashCode => Object.hashAll([
    barrierColor,
    barrierDismissible,
    maxWidth,
    maxHeight,
    dynamicSchemas,
  ]);
}
