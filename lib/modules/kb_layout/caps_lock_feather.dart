import "dart:async";

import "package:config/config.dart";
import "package:config_gen/config_gen.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:motor/motor.dart";
import "package:waywing/core/config.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/core/service_registry.dart";
import "package:waywing/core/feather.dart";
import "package:waywing/services/compositors/compositor.dart";
import "package:waywing/util/derived_value_notifier.dart";
import "package:fz_motion_widgets/fz_motion_widgets.dart";
import "package:waywing/widgets/splash_pulse.dart";
import "package:waywing/widgets/winged_widgets/winged_button.dart";

part "caps_lock_feather.config.dart";

class CapsLockFeather extends Feather<CapsLockConfig> {
  late CompositorService service;

  CapsLockFeather._();

  static void registerFeather(RegisterFeatherCallback<CapsLockFeather, CapsLockConfig> registerFeather) {
    registerFeather(
      "CapsLock",
      FeatherRegistration(
        constructor: CapsLockFeather._,
        configBuilder: CapsLockConfig.fromBlock,
        schemaBuilder: () => CapsLockConfig.schema,
      ),
    );
  }

  @override
  String get name => "CapsLock";

  @override
  Future<void> init(BuildContext context) async {
    service = await serviceRegistry.requestService<CompositorService>(this);
    if (!service.supportCapslock) throw Exception("Capslock not supported by ${service.runtimeType}");
  }

  late final isIndicatorEnabled = DerivedValueNotifier(
    dependencies: [service.isCapslockActive],
    derive: () => config.reserveSpace ? true : service.isCapslockActive.value,
  );
  @override
  late final ValueListenable<List<FeatherComponent>> components = DummyValueNotifier([
    FeatherComponent(
      isIndicatorEnabled: isIndicatorEnabled,
      buildIndicators: (context, popover) {
        return [
          ValueListenableBuilder(
            valueListenable: service.isCapslockActive,
            builder: (context, capsLockActive, child) {
              return ErrorStateIndicator(
                name: "caps\nlock",
                value: "ON",
                visible: !config.reserveSpace ? true : capsLockActive,
              );
            },
          ),
        ];
      },
    ),
  ]);

  @override
  void onConfigUpdated(CapsLockConfig oldConfig) {
    if (oldConfig.reserveSpace != config.reserveSpace) {
      isIndicatorEnabled.value = isIndicatorEnabled.derive();
    }
  }
}

/// Caps Lock indicator.
@Config(documentationName: "CapsLock")
mixin CapsLockConfigBase on CapsLockConfigI {
  /// Keep the indicator's space reserved even when the lock is inactive.
  static const _reserveSpace = BooleanField(defaultTo: false);
}

// TODO: 1 move this to a separate file??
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
