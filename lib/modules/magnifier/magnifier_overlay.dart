import "dart:ui" as ui;

import "package:flutter/gestures.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:waywing/core/config.dart";
import "package:waywing/core/theme.dart";
import "package:waywing/modules/magnifier/lens_geometry.dart";
import "package:waywing/modules/magnifier/pointer_position.dart";
import "package:waywing/widgets/input_region.dart";

/// Mutable zoom and radius state shared by an open magnifier overlay and its
/// wing actions.
class MagnifierSession extends ChangeNotifier {
  static const double minZoom = 1.0;
  static const double maxZoom = 20.0;
  static const double zoomStep = 0.5;
  static const double minRadius = 50.0;
  static const double maxRadius = 400.0;
  static const double radiusStep = 10.0;

  MagnifierSession({
    required double initialZoom,
    required double initialRadius,
    required this.smooth,
    required this.dim,
    required this.borderColor,
  }) : _zoom = initialZoom.clamp(minZoom, maxZoom),
       _radius = initialRadius.clamp(minRadius, maxRadius);

  double _zoom;
  double _radius;
  final bool smooth;
  final double dim;
  final Color? borderColor;

  double get zoom => _zoom;
  double get radius => _radius;

  void adjustZoom(int direction) => _setZoom(_zoom + direction * zoomStep);

  void _setZoom(double value) {
    final next = value.clamp(minZoom, maxZoom);
    if (next == _zoom) return;
    _zoom = next;
    notifyListeners();
  }

  void adjustRadius(int direction) {
    final next = (_radius + direction * radiusStep).clamp(minRadius, maxRadius);
    if (next == _radius) return;
    _radius = next;
    notifyListeners();
  }
}

/// Full-screen transparent overlay that draws a magnified lens around the
/// pointer from a captured snapshot.
class MagnifierOverlay extends StatefulWidget {
  final ui.Image image;
  final MagnifierSession session;
  final VoidCallback onClose;

  const MagnifierOverlay({
    required this.image,
    required this.session,
    required this.onClose,
    super.key,
  });

  @override
  State<MagnifierOverlay> createState() => _MagnifierOverlayState();
}

class _MagnifierOverlayState extends State<MagnifierOverlay> {
  @override
  void dispose() {
    widget.image.dispose();
    widget.session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final waywingTheme = WaywingTheme(mainConfig.theme);
    return MaterialApp(
      title: "WayWing Magnifier",
      debugShowCheckedModeBanner: false,
      themeMode: mainConfig.theme.mode,
      theme: waywingTheme.themeLight,
      darkTheme: waywingTheme.themeDark,
      home: Scaffold(
        backgroundColor: Colors.transparent,
        body: _MagnifierLens(
          image: widget.image,
          session: widget.session,
          onClose: widget.onClose,
        ),
      ),
    );
  }
}

class _MagnifierLens extends StatefulWidget {
  final ui.Image image;
  final MagnifierSession session;
  final VoidCallback onClose;

  const _MagnifierLens({
    required this.image,
    required this.session,
    required this.onClose,
  });

  @override
  State<_MagnifierLens> createState() => _MagnifierLensState();
}

class _MagnifierLensState extends State<_MagnifierLens> {
  Offset? _pointer;
  bool _showFallbackLens = false;
  bool _pointerPollStarted = false;

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_onSessionChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_pointerPollStarted) return;
    _pointerPollStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _pollInitialPointer(0));
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    if (mounted) setState(() {});
  }

  void _pollInitialPointer(int attempt) {
    if (!mounted || _pointer != null) return;
    final position = pointerPositionForView(View.of(context).viewId);
    if (position != null) {
      setState(() => _pointer = position);
      return;
    }
    if (attempt >= 3) {
      setState(() => _showFallbackLens = true);
      return;
    }
    Future.delayed(const Duration(milliseconds: 16), () => _pollInitialPointer(attempt + 1));
  }

  void _updatePointer(Offset position) {
    if (_pointer == position && !_showFallbackLens) return;
    setState(() {
      _pointer = position;
      _showFallbackLens = false;
    });
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final delta = event.scrollDelta.dy;
    if (delta == 0) return;
    final direction = delta < 0 ? 1 : -1;
    if (HardwareKeyboard.instance.isControlPressed) {
      widget.session.adjustRadius(direction);
    } else {
      widget.session.adjustZoom(direction);
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (event.buttons & kSecondaryMouseButton != 0) {
      widget.onClose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final borderColor = session.borderColor ?? Theme.of(context).colorScheme.primary;
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.escape) {
          widget.onClose();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final knownPointer = _pointer;
          final pointer = knownPointer ?? (_showFallbackLens ? size.center(Offset.zero) : null);
          final content = Listener(
            behavior: HitTestBehavior.opaque,
            onPointerSignal: _handlePointerSignal,
            onPointerDown: _handlePointerDown,
            child: MouseRegion(
              onEnter: (event) => _updatePointer(event.localPosition),
              onHover: (event) => _updatePointer(event.localPosition),
              child: CustomPaint(
                size: size,
                painter: _LensPainter(
                  image: widget.image,
                  pointer: pointer ?? Offset.zero,
                  drawLens: pointer != null,
                  zoom: session.zoom,
                  radius: session.radius,
                  smooth: session.smooth,
                  dim: session.dim,
                  borderColor: borderColor,
                ),
              ),
            ),
          );
          if (knownPointer == null) return content;

          final inputRect = _inputRect(knownPointer, size, session.radius * 3);
          return InputRegion.negative(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(child: content),
                Positioned.fromRect(
                  rect: inputRect,
                  child: const InputRegion(child: SizedBox.expand()),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

Rect _inputRect(Offset pointer, Size size, double halfExtent) {
  final left = (pointer.dx - halfExtent).clamp(0.0, size.width);
  final top = (pointer.dy - halfExtent).clamp(0.0, size.height);
  final right = (pointer.dx + halfExtent).clamp(0.0, size.width);
  final bottom = (pointer.dy + halfExtent).clamp(0.0, size.height);
  if (right <= left || bottom <= top) {
    return Rect.fromLTWH(
      pointer.dx.clamp(0.0, size.width - 1),
      pointer.dy.clamp(0.0, size.height - 1),
      1,
      1,
    );
  }
  return Rect.fromLTRB(left, top, right, bottom);
}

class _LensPainter extends CustomPainter {
  final ui.Image image;
  final Offset pointer;
  final bool drawLens;
  final double zoom;
  final double radius;
  final bool smooth;
  final double dim;
  final Color borderColor;

  const _LensPainter({
    required this.image,
    required this.pointer,
    required this.drawLens,
    required this.zoom,
    required this.radius,
    required this.smooth,
    required this.dim,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!drawLens || size.isEmpty || image.width == 0 || image.height == 0) return;

    final geometry = computeLensGeometry(
      imageSize: Size(image.width.toDouble(), image.height.toDouble()),
      overlaySize: size,
      pointer: pointer,
      zoom: zoom,
      radius: radius,
    );

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawCircle(pointer.translate(0, 4), radius, shadowPaint);

    canvas.drawCircle(
      pointer,
      radius,
      Paint()
        ..shader = ui.ImageShader(
          image,
          ui.TileMode.clamp,
          ui.TileMode.clamp,
          geometry.matrix,
          filterQuality: smooth ? FilterQuality.low : FilterQuality.none,
        )
        ..isAntiAlias = true,
    );

    if (dim > 0) {
      canvas.drawCircle(
        pointer,
        radius,
        Paint()
          ..color = Colors.black.withValues(alpha: dim.clamp(0, 1))
          ..isAntiAlias = true,
      );
    }

    canvas.drawCircle(
      pointer,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = borderColor
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _LensPainter oldDelegate) {
    return oldDelegate.image != image ||
        oldDelegate.pointer != pointer ||
        oldDelegate.drawLens != drawLens ||
        oldDelegate.zoom != zoom ||
        oldDelegate.radius != radius ||
        oldDelegate.smooth != smooth ||
        oldDelegate.dim != dim ||
        oldDelegate.borderColor != borderColor;
  }
}
