// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'image_wing.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin ImageConfigI {
  /// Path to the image file. Use an absolute path.
  String get path;

  @ConfigDocDefault<BoxFit>(BoxFit.cover)
  /// How the image fits the available space.
  BoxFit get fit;

  @ConfigDocDefault<Alignment>(Alignment.center)
  /// How the image is aligned inside the available space.
  Alignment get alignment;
}

class ImageConfig extends ConfigBaseI with ImageConfigI, ImageConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'path': ImageConfigBase._path,
      'fit': ImageConfigBase._fit,
      'alignment': ImageConfigBase._alignment,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final String path;
  @override
  final BoxFit fit;
  @override
  final Alignment alignment;

  ImageConfig({required this.path, BoxFit? fit, Alignment? alignment})
    : fit = fit ?? BoxFit.cover,
      alignment = alignment ?? Alignment.center;

  factory ImageConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return ImageConfig(
      path: fields['path'],
      fit: fields['fit'],
      alignment: fields['alignment'],
    );
  }

  @override
  String toString() {
    return '''ImageConfig(
	path = $path,
	fit = $fit,
	alignment = $alignment
)''';
  }

  @override
  bool operator ==(covariant ImageConfig other) {
    return path == other.path &&
        fit == other.fit &&
        alignment == other.alignment;
  }

  @override
  int get hashCode => Object.hashAll([path, fit, alignment]);
}
