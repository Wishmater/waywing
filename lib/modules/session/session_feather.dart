import "dart:math";

import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:fz_icons/fz_icons.dart";
import "package:waywing/core/config.dart";
import "package:waywing/core/feather.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/core/server.dart";
import "package:waywing/core/service_registry.dart";
import "package:waywing/modules/session/os_info_service.dart";
import "package:waywing/modules/session/session_service.dart";
import "package:waywing/widgets/winged_widgets/winged_button.dart";
import "package:waywing/widgets/winged_widgets/winged_modal.dart";
import "package:waywing/widgets/winged_widgets/winged_popover.dart";

class SessionFeather extends Feather {
  late SessionService service;
  late OsInfoService osInfoService;

  SessionFeather._();

  static void registerFeather(RegisterFeatherCallback<SessionFeather, void> registerFeather) {
    registerFeather(
      "Session",
      FeatherRegistration(
        constructor: SessionFeather._,
      ),
    );
  }

  @override
  late final Map<String, WaywingAction>? actions = {
    "sleep": WaywingAction(
      "Put the computer/laptop to sleep",
      (_, _) {
        Future.delayed(Duration.zero, () => service.sleep());
        return WaywingResponse.ok();
      },
    ),
    // "lock": WaywingAction(
    //   "Activate screen lock",
    //   (_) {
    //     Future.delayed(Duration.zero, () => service.lock());
    //     return WaywingResponse.ok();
    //   },
    // ),
  };

  @override
  String get name => "Session";

  @override
  Future<void> init(BuildContext context) async {
    service = await serviceRegistry.requestService<SessionService>(this);
    osInfoService = await serviceRegistry.requestService<OsInfoService>(this);
  }

  @override
  ValueListenable<List<FeatherComponent>> get components => ValueNotifier([sessionComponent]);

  late final sessionComponent = FeatherComponent(
    buildIndicators: (context, popover) {
      final allowFlutterFallback = mainConfig.theme.iconPriority.contains(IconType.flutter);
      final priorities = [
        ...mainConfig.theme.iconPriority.where((e) => e != IconType.flutter),
        if (allowFlutterFallback) IconType.flutter, // make sure flutter is the last option for this
      ];
      return [
        WingedButton(
          onTap: (_, _) => popover!.togglePopover(),
          child: FzIcon(
            iconNames: [osInfoService.logo ?? "", "distributor-logo-${osInfoService.osId}"],
            textIcon: osInfoService.osIcon,
            flutterIcon: Symbols.power_settings_new,
            iconPriorities: priorities,
            // TODO: 3 won't this override the fallback mechanism if the text glyph is not found? (see #168)
            textIconBuilder: (context) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return TextIcon(
                    text: osInfoService.osIcon!,
                    alignment: Alignment.centerLeft, // assumes the icons are aspectRatio=1
                    size: min(TextIcon.getIconEffectiveSize(context), constraints.maxHeight * 0.8),
                  );
                },
              );
            },
          ),
        ),
      ];
    },
    buildPopover: (context) => _SessionPopover(service),
  );
}

class _SessionPopover extends StatelessWidget {
  final SessionService service;

  const _SessionPopover(this.service);

  @override
  Widget build(BuildContext context) {
    final actions = <_SessionAction>[
      if (service.canLock.canDo)
        _SessionAction(
          label: "Lock",
          flutterIcon: Symbols.lock,
          iconNames: ["system-lock-screen"],
          textIcon: "󰌾", // nf-md-lock
          run: service.lock,
        ),
      if (service.canSleep.canDo)
        _SessionAction(
          label: "Sleep",
          flutterIcon: Symbols.sleep,
          iconNames: ["system-suspend"],
          textIcon: "󰒲", // nf-md-sleep
          run: service.sleep,
          confirm: "Sleep this computer?",
        ),
      if (service.canReboot.canDo)
        _SessionAction(
          label: "Reboot",
          flutterIcon: Symbols.replay,
          iconNames: ["system-reboot"],
          textIcon: "󰑙", // nf-md-replay
          run: service.reboot,
          confirm: "Reboot this computer?",
          dangerous: true,
        ),
      if (service.canPowerOff.canDo)
        _SessionAction(
          label: "Shutdown",
          flutterIcon: Symbols.mode_off_on,
          iconNames: ["system-shutdown"],
          textIcon: "󰐥", // nf-md-power
          run: service.powerOff,
          confirm: "Shut down this computer?",
          dangerous: true,
        ),
    ];
    return SizedBox(
      width: 200,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            for (var i = 0; i < actions.length; i += 2)
              Row(
                spacing: 8,
                children: [
                  for (final action in actions.skip(i).take(2)) Expanded(child: _SessionActionTile(action)),
                  if (actions.length - i == 1) const Spacer(),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _SessionAction {
  final String label;
  final IconData flutterIcon;
  final List<String> iconNames;
  final String textIcon;
  final Future<void> Function() run;

  /// Question shown in a confirmation dialog before running the action.
  /// If null, the action runs immediately.
  final String? confirm;

  /// Tints the action with the theme error colors.
  final bool dangerous;

  const _SessionAction({
    required this.label,
    required this.flutterIcon,
    required this.iconNames,
    required this.textIcon,
    required this.run,
    this.confirm,
    this.dangerous = false,
  });
}

class _SessionActionTile extends StatelessWidget {
  final _SessionAction action;

  const _SessionActionTile(this.action);

  @override
  Widget build(BuildContext context) {
    if (action.confirm == null) {
      return _buildButton(context, onTap: (_, _) => action.run());
    }
    return WingedModal(
      fixedDestinationAnchor: null,
      builder: (context, modal, _) {
        return _buildButton(context, onTap: (_, _) => modal.showPopover());
      },
      dialogBuilder: (context, modal, _, _) {
        return _SessionConfirmDialog(action: action, modal: modal);
      },
    );
  }

  Widget _buildButton(BuildContext context, {required WingedActionCallback<void> onTap}) {
    final colors = Theme.of(context).colorScheme;
    Widget result = WingedButton(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          FzIcon(
            flutterIcon: action.flutterIcon,
            iconNames: action.iconNames,
            textIcon: action.textIcon,
          ),
          Text(
            action.label,
            style: TextStyle(color: colors.onSurface.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
    if (action.dangerous) {
      // Ink instead of WingedButton.color so the splash isn't hidden behind
      // the background and can extend past the button.
      result = Ink(
        decoration: BoxDecoration(
          color: colors.errorContainer.withValues(alpha: 0.4),
          borderRadius: BorderRadius.all(Radius.circular(mainConfig.theme.buttonRounding)),
        ),
        child: result,
      );
    }
    return result;
  }
}

class _SessionConfirmDialog extends StatelessWidget {
  final _SessionAction action;
  final WingedPopoverController modal;

  const _SessionConfirmDialog({
    required this.action,
    required this.modal,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicWidth(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(action.confirm!),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                WingedButton(
                  autofocus: true,
                  containedInkWell: true,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  onTap: (_, _) => modal.hidePopover(),
                  child: const Text("Cancel"),
                ),
                WingedButton(
                  containedInkWell: true,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  color: action.dangerous ? Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.4) : null,
                  onTap: (_, _) {
                    modal.hidePopover();
                    Future.delayed(Duration.zero, action.run);
                  },
                  child: Text(action.label),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
