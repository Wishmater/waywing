import "dart:typed_data";
import "dart:ui";

import "package:flutter_test/flutter_test.dart";
import "package:waywing/modules/magnifier/lens_geometry.dart";

Offset _mapPoint(Float64List matrix, Offset point) {
  return Offset(
    matrix[0] * point.dx + matrix[4] * point.dy + matrix[12],
    matrix[1] * point.dx + matrix[5] * point.dy + matrix[13],
  );
}

void main() {
  const overlay = Size(1280, 720);
  const image = Size(1920, 1080);

  test("lens maps image pixels to overlay coordinates at HiDPI", () {
    final geometry = computeLensGeometry(
      imageSize: image,
      overlaySize: overlay,
      pointer: const Offset(400, 300),
      zoom: 3,
      radius: 180,
    );

    expect(_mapPoint(geometry.matrix, const Offset(600, 450)), const Offset(400, 300));
    expect(_mapPoint(geometry.matrix, Offset.zero), const Offset(-800, -600));
    expect(_mapPoint(geometry.matrix, const Offset(1920, 1080)), const Offset(3040, 1560));
    expect(geometry.destination, Rect.fromCircle(center: const Offset(400, 300), radius: 180));
  });

  test("screen edges map without shifting the source", () {
    final geometry = computeLensGeometry(
      imageSize: image,
      overlaySize: overlay,
      pointer: const Offset(10, 20),
      zoom: 3,
      radius: 180,
    );

    expect(_mapPoint(geometry.matrix, Offset.zero), const Offset(-20, -40));
  });
}
