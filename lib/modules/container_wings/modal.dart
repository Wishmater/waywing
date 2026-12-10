import "dart:math";

import "package:config/config.dart";
import "package:config_gen/config_gen.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:fz_icons/fz_icons.dart";
import "package:waywing/core/config.dart";
import "package:waywing/core/feather.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/core/server.dart";
import "package:waywing/core/wing.dart";
import "package:waywing/util/config_fields.dart";
import "package:waywing/widgets/hideable.dart";
import "package:waywing/widgets/input_region.dart";
import "package:waywing/widgets/keyboard_focus.dart";
import "package:fz_motion_widgets/fz_motion_widgets.dart";
import "package:fz_shapes/fz_shapes.dart";
import "package:waywing/widgets/winged_widgets/winged_container.dart";
import "package:waywing/widgets/winged_widgets/winged_popover_provider.dart";

part "modal.config.dart";

class ModalWing extends Wing<ModalConfig> {
  ModalWing._();

  static void registerFeather(RegisterFeatherCallback<ModalWing, ModalConfig> registerFeather) {
    registerFeather(
      "Modal",
      FeatherRegistration<ModalWing, ModalConfig>(
        constructor: ModalWing._,
        schemaBuilder: () => ModalConfig.schema,
        configBuilder: ModalConfig.fromBlock,
      ),
    );
  }

  @override
  String get name => "Modal";

  late Feather feather = config.getFeatherInstance(uniqueId);

  @override
  List<Feather> getFeathers() => [feather];

  @override
  void onConfigUpdated(ModalConfig oldConfig) {
    feather = config.getFeatherInstance(uniqueId);
  }

  final show = ValueNotifier(false);

  @override
  String get actionsPath => feather.prettyUniqueId.replaceAll("${prettyUniqueId.split(".").last}.", "");

  late final other = <String, WaywingAction>{
    "asd": WaywingAction("Toggle the modal", (request, _) {
      show.value = !show.value;
      return WaywingResponse.ok();
    }),
  };

  @override
  late final Map<String, WaywingAction>? actions = {
    "show": WaywingAction(
      "Show the modal",
      (request, _) {
        show.value = true;
        return WaywingResponse.ok();
      },
    ),
    "hide": WaywingAction(
      "Hide the modal",
      (request, _) {
        show.value = false;
        return WaywingResponse.ok();
      },
    ),
    "toggle": WaywingAction(
      "Toggle the modal",
      (request, _) {
        show.value = !show.value;
        return WaywingResponse.ok();
      },
    ),
  };

  @override
  Widget buildWing(BuildContext context, EdgeInsets rerservedSpace) {
    return NotificationListener<CloseRequestNotification>(
      onNotification: (_) {
        show.value = false;
        return true;
      },
      child: ValueListenableBuilder(
        valueListenable: show,
        builder: (contex, show, _) {
          // TODO: 3 make animation respect config for _animationFitting (see #78)
          final result = Hideable(
            show: show,
            builder: (context, _) {
              return FutureBuilder(
                future: featherRegistry.awaitInitialization(feather),
                builder: (context, snapshot) {
                  Widget result;
                  // TODO: 2 add animation to snapshot status change (see #166)
                  if (snapshot.hasError) {
                    result = Padding(
                      padding: const EdgeInsets.all(16),
                      child: Focus(
                        autofocus: true,
                        child: FzIcon(
                          // TODO: 2 add details of the error, maybe show extract this feather error-handling (see #167)
                          // logic into a widget that can be used in multiple places
                          flutterIcon: Symbols.error,
                          color: mainConfig.theme.errorColor,
                        ),
                      ),
                    );
                  } else if (snapshot.connectionState != ConnectionState.done) {
                    result = Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox.square(
                        dimension: 32,
                        child: Focus(
                          autofocus: true,
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    );
                  } else {
                    final screenSize = MediaQuery.sizeOf(context);
                    final availableSize = Size(
                      screenSize.width - rerservedSpace.horizontal,
                      screenSize.height - rerservedSpace.vertical,
                    );
                    result = ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: min(availableSize.width, config.maxWidth?.toDouble() ?? double.infinity),
                        maxHeight: min(availableSize.height, config.maxHeight?.toDouble() ?? double.infinity),
                      ),
                      child: ValueListenableBuilder(
                        valueListenable: feather.components,
                        builder: (context, components, _) {
                          // TODO: 1 what to do when there are several/no components (see #43)
                          return components.first.buildPopover!(context);
                        },
                      ),
                    );
                  }
                  return WingedContainer(
                    motion: mainConfig.motions.expressive.spatial.slow,
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    addInputRegion: false,
                    shape: ExternalRoundedCornersBorder(
                      borderRadius: BorderRadius.all(Radius.circular(mainConfig.theme.containerRounding)),
                    ),
                    unfocusContainerOnMouseExit: false,
                    child: KeyboardFocus(
                      debugLabel: "Modal",
                      mode: KeyboardFocusMode.exclusive,
                      request: show,
                      child: CallbackShortcuts(
                        bindings: {
                          const SingleActivator(LogicalKeyboardKey.escape): () {
                            this.show.value = false;
                          },
                        },
                        child: result,
                      ),
                    ),
                  );
                },
              );
            },
          );

          return InputRegion(
            active: show,
            child: IgnorePointer(
              ignoring: !show,
              child: GestureDetector(
                onTap: () => this.show.value = false,
                child: MotionContainer(
                  motion: mainConfig.motions.expressive.spatial.normal,
                  // TODO: 2 allow user to change alignment, including fractional alignments (see #48)
                  alignment: Alignment.center,
                  padding: rerservedSpace,
                  color: !show ? Colors.transparent : config.barrierColor,
                  child: result,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A wing that displays a single feather as a modal overlay.
@Config(documentationName: "Modal")
mixin ModalConfigBase on ModalConfigI {
  /// Color of the backdrop behind the modal.
  static const _barrierColor = ColorField(defaultTo: MyColor(0x8A000000));

  /// Whether clicking the backdrop closes the modal. Currently not implemented.
  static const _barrierDismissible = BooleanField(defaultTo: true);

  /// Maximum modal width.
  static const _maxWidth = DoubleNumberField(nullable: true, validator: _heightWidth);

  /// Maximum modal height.
  static const _maxHeight = DoubleNumberField(nullable: true, validator: _heightWidth);

  static Map<String, ({BlockSchema schema, dynamic Function(BlockData) from})> _getDynamicSchemaTables() =>
      featherRegistry.getDynamicFeathersSchemas();

  // TODO: 2 validate that has 1 and only 1 feather (see #46)
  (String, Object) get feather => dynamicSchemas.first;

  T getFeatherInstance<T extends Feather>(String uniqueIdPrefix) {
    return getFeatherInstancesStatic<T>([feather], uniqueIdPrefix).first;
  }
}

ValidatorResult<double> _heightWidth(double value, Position position) {
  if (value < 200) {
    return ValidatorError(
      RangeValidationError<double>(start: 200, end: double.infinity, actual: value, position: position),
    );
  }
  return ValidatorSuccess();
}

