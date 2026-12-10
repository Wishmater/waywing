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

  @ConfigDocDefault<double>(1)
  /// Opacity of the image, from `0` (invisible) to `1` (fully opaque).
  double get opacity;

  @ConfigDocDefault<double>(0)
  /// Strength of a black overlay painted over the image, from `0` to `1`.
  double get dim;

  @ConfigDocDefault<double>(0)
  /// Gaussian blur sigma in logical pixels. `0` disables the blur.
  double get blur;

  /// Opacity when the image is not focused. Defaults to `opacity`.
  double? get unfocusedOpacity;

  /// Dim when the image is not focused. Defaults to `dim`.
  double? get unfocusedDim;

  /// Blur when the image is not focused. Defaults to `blur`.
  double? get unfocusedBlur;
}

class ImageConfig extends ConfigBaseI with ImageConfigI, ImageConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'path': ImageConfigBase._path,
      'fit': ImageConfigBase._fit,
      'alignment': ImageConfigBase._alignment,
      'opacity': ImageConfigBase._opacity,
      'dim': ImageConfigBase._dim,
      'blur': ImageConfigBase._blur,
      'unfocusedOpacity': ImageConfigBase._unfocusedOpacity,
      'unfocusedDim': ImageConfigBase._unfocusedDim,
      'unfocusedBlur': ImageConfigBase._unfocusedBlur,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final String path;
  @override
  final BoxFit fit;
  @override
  final Alignment alignment;
  @override
  final double opacity;
  @override
  final double dim;
  @override
  final double blur;
  @override
  final double? unfocusedOpacity;
  @override
  final double? unfocusedDim;
  @override
  final double? unfocusedBlur;

  ImageConfig({
    required this.path,
    BoxFit? fit,
    Alignment? alignment,
    double? opacity,
    double? dim,
    double? blur,
    this.unfocusedOpacity,
    this.unfocusedDim,
    this.unfocusedBlur,
  }) : fit = fit ?? BoxFit.cover,
       alignment = alignment ?? Alignment.center,
       opacity = opacity ?? 1,
       dim = dim ?? 0,
       blur = blur ?? 0;

  factory ImageConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return ImageConfig(
      path: fields['path'],
      fit: fields['fit'],
      alignment: fields['alignment'],
      opacity: fields['opacity'],
      dim: fields['dim'],
      blur: fields['blur'],
      unfocusedOpacity: fields['unfocusedOpacity'],
      unfocusedDim: fields['unfocusedDim'],
      unfocusedBlur: fields['unfocusedBlur'],
    );
  }

  @override
  String toString() {
    return '''ImageConfig(
	path = $path,
	fit = $fit,
	alignment = $alignment,
	opacity = $opacity,
	dim = $dim,
	blur = $blur,
	unfocusedOpacity = $unfocusedOpacity,
	unfocusedDim = $unfocusedDim,
	unfocusedBlur = $unfocusedBlur
)''';
  }

  @override
  bool operator ==(covariant ImageConfig other) {
    return path == other.path &&
        fit == other.fit &&
        alignment == other.alignment &&
        opacity == other.opacity &&
        dim == other.dim &&
        blur == other.blur &&
        unfocusedOpacity == other.unfocusedOpacity &&
        unfocusedDim == other.unfocusedDim &&
        unfocusedBlur == other.unfocusedBlur;
  }

  @override
  int get hashCode => Object.hashAll([
    path,
    fit,
    alignment,
    opacity,
    dim,
    blur,
    unfocusedOpacity,
    unfocusedDim,
    unfocusedBlur,
  ]);
}
