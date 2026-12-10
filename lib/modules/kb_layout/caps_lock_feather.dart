import "dart:async";

import "package:config/config.dart";
import "package:config_gen/config_gen.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/core/service_registry.dart";
import "package:waywing/core/feather.dart";
import "package:waywing/modules/kb_layout/error_state_indicator.dart";
import "package:waywing/services/compositors/compositor.dart";
import "package:waywing/util/derived_value_notifier.dart";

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
