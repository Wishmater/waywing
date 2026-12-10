import "dart:io";

import "package:config/config.dart";
import "package:config_gen/config_gen.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:waywing/core/feather.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/core/wing.dart";
import "package:waywing/util/config_fields.dart";
import "package:waywing/util/derived_value_notifier.dart";

part "image_wing.config.dart";

class ImageWing extends Wing<ImageConfig> {
  ImageWing._();

  static void registerFeather(RegisterFeatherCallback<ImageWing, ImageConfig> registerFeather) {
    registerFeather(
      "Image",
      FeatherRegistration(
        constructor: ImageWing._,
        schemaBuilder: () => ImageConfig.schema,
        configBuilder: ImageConfig.fromBlock,
      ),
    );
  }

  @override
  String get name => "Image";

  @override
  late final ValueListenable<List<FeatherComponent>> components = DummyValueNotifier([component]);

  late final component = FeatherComponent(
    wantsContainer: false,
    isPopoverEnabled: DummyValueNotifier(false),
    buildIndicators: (context, popover) => [_buildImage()],
    buildPopover: (context) => _buildImage(),
  );

  @override
  Future<void> init(BuildContext context) async => _warnIfMissing();

  @override
  void onConfigUpdated(ImageConfig oldConfig) => _warnIfMissing();

  void _warnIfMissing() {
    if (!File(config.path).existsSync()) {
      logger.warning("Image file not found: ${config.path}");
    }
  }

  @override
  Widget buildWing(BuildContext context, EdgeInsets rerservedSpace) {
    return Positioned.fill(
      child: IgnorePointer(child: _buildImage()),
    );
  }

  Widget _buildImage() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: constraints.hasBoundedWidth ? constraints.maxWidth : null,
          height: constraints.hasBoundedHeight ? constraints.maxHeight : null,
          child: Image.file(
            File(config.path),
            fit: config.fit,
            alignment: config.alignment,
            errorBuilder: (context, _, _) => const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}

/// An image that fills the space it is placed in.
@Config(documentationName: "Image")
mixin ImageConfigBase on ImageConfigI {
  /// Path to the image file. Use an absolute path.
  static const _path = StringField();

  /// How the image fits the available space.
  static const _fit = EnumField(BoxFit.values, defaultTo: BoxFit.cover);

  /// How the image is aligned inside the available space.
  static const _alignment = AlignmentField(defaultTo: Alignment.center);
}
