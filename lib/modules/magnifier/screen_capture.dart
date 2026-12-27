import "dart:async";
import "dart:ffi";
import "dart:typed_data";
import "dart:ui" as ui;

import "package:ffi/ffi.dart";

class ScreenCaptureException implements Exception {
  final String message;

  const ScreenCaptureException(this.message);

  @override
  String toString() => "ScreenCaptureException: $message";
}

/// The raw contents of a wlr-screencopy frame.
///
/// [pixels] uses the wl_shm layout described by [format], with [stride] bytes
/// per row. If [yInvert] is true, the first row in memory is the bottom row.
class CapturedFrame {
  final int format;
  final int width;
  final int height;
  final int stride;
  final bool yInvert;
  final Uint8List pixels;

  const CapturedFrame({
    required this.format,
    required this.width,
    required this.height,
    required this.stride,
    required this.yInvert,
    required this.pixels,
  });

  Future<ui.Image> toImage() {
    final rgba = _toRgba();
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rgba,
      width,
      height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }

  Uint8List _toRgba() {
    // wl_shm formats 0 and 1, the two formats every compositor offers.
    const argb8888 = 0;
    const xrgb8888 = 1;
    if (format != argb8888 && format != xrgb8888) {
      throw ScreenCaptureException("Unsupported wl_shm format $format");
    }
    if (width <= 0 || height <= 0 || stride < width * 4) {
      throw ScreenCaptureException(
        "Invalid frame dimensions: ${width}x$height, stride $stride",
      );
    }
    if (pixels.length < stride * height) {
      throw ScreenCaptureException(
        "Frame buffer is too short: ${pixels.length} bytes, need ${stride * height}",
      );
    }

    final rowBytes = width * 4;
    final result = Uint8List(rowBytes * height);
    final preserveAlpha = format == argb8888;
    for (var y = 0; y < height; y++) {
      final sourceY = yInvert ? height - 1 - y : y;
      var source = sourceY * stride;
      var target = y * rowBytes;
      for (var x = 0; x < width; x++) {
        // wl_shm 32-bit formats are native-endian 0xAARRGGBB on Linux:
        // bytes in memory are [B, G, R, A].
        result[target] = pixels[source + 2];
        result[target + 1] = pixels[source + 1];
        result[target + 2] = pixels[source];
        result[target + 3] = preserveAlpha ? pixels[source + 3] : 255;
        source += 4;
        target += 4;
      }
    }
    return result;
  }
}

typedef _CaptureNativeCallback = Void Function(
  Int32 result,
  Int32 failure,
  Uint32 format,
  Uint32 width,
  Uint32 height,
  Uint32 stride,
  Uint8 yInvert,
  Pointer<Uint8> pixels,
  Size length,
);

@Native<Uint8 Function()>(symbol: "waywing_capture_available")
external int _captureAvailable();

@Native<
  Int32 Function(
    Pointer<Utf8>,
    Pointer<NativeFunction<_CaptureNativeCallback>>,
  )
>(symbol: "waywing_capture_output")
external int _captureOutput(
  Pointer<Utf8> outputName,
  Pointer<NativeFunction<_CaptureNativeCallback>> callback,
);

final Set<NativeCallable<_CaptureNativeCallback>> _activeCallbacks = {};

abstract final class ScreenCapture {
  static bool get available => _captureAvailable() != 0;

  static Future<CapturedFrame> capture({String? output}) async {
    final completer = Completer<CapturedFrame>();
    late final NativeCallable<_CaptureNativeCallback> callable;
    callable = NativeCallable<_CaptureNativeCallback>.isolateLocal((
      int result,
      int failure,
      int format,
      int width,
      int height,
      int stride,
      int yInvert,
      Pointer<Uint8> pixels,
      int length,
    ) {
      if (completer.isCompleted) return;
      try {
        if (result != 0) {
          completer.completeError(ScreenCaptureException(_failureMessage(failure)));
          return;
        }
        final bytes = pixels == nullptr || length == 0 ? Uint8List(0) : Uint8List.fromList(pixels.asTypedList(length));
        completer.complete(
          CapturedFrame(
            format: format,
            width: width,
            height: height,
            stride: stride,
            yInvert: yInvert != 0,
            pixels: bytes,
          ),
        );
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    _activeCallbacks.add(callable);

    Pointer<Utf8>? nativeOutput;
    try {
      nativeOutput = output?.toNativeUtf8();
      final status = _captureOutput(nativeOutput ?? nullptr, callable.nativeFunction);
      if (status != 0) {
        throw ScreenCaptureException("Could not start capture ($status)");
      }
      return await completer.future;
    } finally {
      if (nativeOutput != null) malloc.free(nativeOutput);
      _activeCallbacks.remove(callable);
      callable.close();
    }
  }

  static Future<ui.Image> captureImage({String? output}) async {
    final frame = await capture(output: output);
    return frame.toImage();
  }

  static String _failureMessage(int failure) {
    return switch (failure) {
      1 => "the compositor failed to copy the frame",
      2 => "the compositor offered no wl_shm buffer",
      3 => "the compositor offered invalid buffer dimensions",
      4 => "the capture buffer could not be allocated",
      _ => "unknown capture failure $failure",
    };
  }
}
