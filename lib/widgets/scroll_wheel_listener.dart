import "package:flutter/gestures.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";

/// Intercepts mouse-wheel and trackpad scrolling for [child].
///
/// If the nearest enclosing [Scrollable] can scroll and Shift is not held, the
/// event is left untouched so the scrollable scrolls normally. Otherwise
/// [onScroll] is called with a signed delta (positive scrolls down or right)
/// and the enclosing scrollable is prevented from scrolling as well.
///
/// Must be placed inside the scrollable content to detect that scrollable.
class ScrollWheelListener extends StatelessWidget {
  final Widget child;
  final ValueChanged<double> onScroll;

  const ScrollWheelListener({
    required this.child,
    required this.onScroll,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final scrollable = Scrollable.maybeOf(context);
    return Listener(
      onPointerSignal: (pointerSignal) {
        if (pointerSignal is! PointerScrollEvent) return;
        final delta = pointerSignal.scrollDelta.dy != 0 ? pointerSignal.scrollDelta.dy : pointerSignal.scrollDelta.dx;
        if (delta == 0) return;
        final canScroll =
            scrollable != null && scrollable.position.hasContentDimensions && scrollable.position.maxScrollExtent > 0;
        if (canScroll && !HardwareKeyboard.instance.isShiftPressed) return;
        GestureBinding.instance.pointerSignalResolver.register(pointerSignal, (_) => onScroll(delta));
      },
      child: child,
    );
  }
}
