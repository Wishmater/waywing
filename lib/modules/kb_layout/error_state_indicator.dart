import "package:flutter/material.dart";
import "package:fz_motion_widgets/fz_motion_widgets.dart";
import "package:motor/motor.dart";
import "package:waywing/core/config.dart";
import "package:waywing/widgets/splash_pulse.dart";
import "package:waywing/widgets/winged_widgets/winged_button.dart";

class ErrorStateIndicator extends StatefulWidget {
  final String name;
  final String value;
  final bool visible;

  /// for visibility, defautls to standard.effects.normal
  final Motion? motion;

  const ErrorStateIndicator({
    required this.name,
    required this.value,
    this.visible = true,
    this.motion,
    super.key,
  });

  @override
  State<ErrorStateIndicator> createState() => _ErrorStateIndicatorState();
}

class _ErrorStateIndicatorState extends State<ErrorStateIndicator> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onErrorContainer;
    final shadowColor = theme.colorScheme.onError;
    Widget result = WingedButton(
      child: Wrap(
        direction: Axis.vertical,
        crossAxisAlignment: WrapCrossAlignment.center,
        runAlignment: WrapAlignment.center,
        alignment: WrapAlignment.center,
        spacing: 2,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              widget.name,
              style: theme.textTheme.labelSmall!.copyWith(
                height: 1,
                color: textColor,
                shadows: [
                  Shadow(offset: Offset(1, 1), color: shadowColor),
                  Shadow(offset: Offset(-1, -1), color: shadowColor),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Text(
            widget.value,
            style: theme.textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.w600,
              color: textColor,
              height: 1,
              shadows: [
                Shadow(offset: Offset(1, 1), color: shadowColor),
                Shadow(offset: Offset(-1, -1), color: shadowColor),
              ],
            ),
          ),
        ],
      ),
    );
    if (widget.visible) {
      result = SplashPulse(
        color: theme.colorScheme.error.withValues(alpha: 0.5),
        child: result,
      );
    } else {
      result = ExcludeFocusTraversal(
        child: IgnorePointer(
          child: result,
        ),
      );
    }
    return MotionOpacity(
      opacity: widget.visible ? 1 : 0,
      motion: widget.motion ?? mainConfig.motions.standard.effects.normal,
      child: result,
    );
  }
}
