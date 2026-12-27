import "dart:typed_data";
import "dart:ui";

class LensGeometry {
  /// Column-major matrix mapping image pixels to overlay logical coordinates.
  final Float64List matrix;
  final Rect destination;

  const LensGeometry({required this.matrix, required this.destination});
}

LensGeometry computeLensGeometry({
  required Size imageSize,
  required Size overlaySize,
  required Offset pointer,
  required double zoom,
  required double radius,
}) {
  final scaleX = imageSize.width / overlaySize.width;
  final scaleY = imageSize.height / overlaySize.height;
  final matrix = Float64List.fromList([
    zoom / scaleX,
    0,
    0,
    0,
    0,
    zoom / scaleY,
    0,
    0,
    0,
    0,
    1,
    0,
    pointer.dx * (1 - zoom),
    pointer.dy * (1 - zoom),
    0,
    1,
  ]);
  return LensGeometry(
    matrix: matrix,
    destination: Rect.fromCircle(center: pointer, radius: radius),
  );
}
