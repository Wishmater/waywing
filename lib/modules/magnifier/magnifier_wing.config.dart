// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'magnifier_wing.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin MagnifierConfigI {
  @ConfigDocDefault<double>(3)
  /// Initial magnification when the lens opens, between `1` and `20`.
  double get zoom;

  @ConfigDocDefault<double>(180)
  /// Lens radius in logical pixels, between `50` and `400`.
  double get radius;

  @ConfigDocDefault<bool>(false)
  /// Sample the magnified image smoothly instead of with sharp pixels.
  bool get smooth;

  @ConfigDocDefault<double>(0)
  /// Strength of a black overlay on the magnified image, from `0` to `1`.
  double get dim;

  /// Color of the lens ring. Defaults to the theme's primary color.
  MyColor? get borderColor;
}

class MagnifierConfig extends ConfigBaseI
    with MagnifierConfigI, MagnifierConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'zoom': MagnifierConfigBase._zoom,
      'radius': MagnifierConfigBase._radius,
      'smooth': MagnifierConfigBase._smooth,
      'dim': MagnifierConfigBase._dim,
      'borderColor': MagnifierConfigBase._borderColor,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final double zoom;
  @override
  final double radius;
  @override
  final bool smooth;
  @override
  final double dim;
  @override
  final MyColor? borderColor;

  MagnifierConfig({
    double? zoom,
    double? radius,
    bool? smooth,
    double? dim,
    this.borderColor,
  }) : zoom = zoom ?? 3,
       radius = radius ?? 180,
       smooth = smooth ?? false,
       dim = dim ?? 0;

  factory MagnifierConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return MagnifierConfig(
      zoom: fields['zoom'],
      radius: fields['radius'],
      smooth: fields['smooth'],
      dim: fields['dim'],
      borderColor: fields['borderColor'],
    );
  }

  @override
  String toString() {
    return '''MagnifierConfig(
	zoom = $zoom,
	radius = $radius,
	smooth = $smooth,
	dim = $dim,
	borderColor = $borderColor
)''';
  }

  @override
  bool operator ==(covariant MagnifierConfig other) {
    return zoom == other.zoom &&
        radius == other.radius &&
        smooth == other.smooth &&
        dim == other.dim &&
        borderColor == other.borderColor;
  }

  @override
  int get hashCode => Object.hashAll([zoom, radius, smooth, dim, borderColor]);
}
