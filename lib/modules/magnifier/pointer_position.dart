import "dart:ffi";
import "dart:ui" show Offset;

import "package:ffi/ffi.dart";

@Native<Uint8 Function(Int64, Pointer<Double>, Pointer<Double>)>(symbol: "waywing_pointer_position")
external int _pointerPosition(int viewId, Pointer<Double> x, Pointer<Double> y);

Offset? pointerPositionForView(int viewId) {
  final out = malloc<Double>(2);
  try {
    if (_pointerPosition(viewId, out, out + 1) == 0) return null;
    return Offset(out[0], out[1]);
  } finally {
    malloc.free(out);
  }
}
