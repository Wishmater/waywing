import "package:config/config.dart";
import "package:config_gen/config_gen.dart";

part "volume_config.config.dart";

/// Audio volume service.
@Config(documentationName: "VolumeService")
mixin VolumeServiceConfigBase on VolumeServiceConfigI {
  /// Maximum volume percentage.
  static const _maxVolume = IntegerNumberField(defaultTo: 100);

  /// Step size in percent for volume changes.
  static const _volumeStep = IntegerNumberField(defaultTo: 5);

  /// Group application volume controls by application instead of by stream.
  static const _groupByApplication = BooleanField(defaultTo: true);
}

/// Volume controls and indicators.
@Config(documentationName: "Volume")
mixin VolumeConfigBase on VolumeConfigI {
  /// Maximum volume percentage for this Volume feather. Defaults to `VolumeService.maxVolume`.
  static const _maxVolume = IntegerNumberField(nullable: true);

  /// Step size in percent for this Volume feather. Defaults to `VolumeService.volumeStep`.
  static const _volumeStep = IntegerNumberField(nullable: true);

  /// Show the volume percentage next to the volume icon.
  static const _showPercentageIndicator = BooleanField(defaultTo: true);

  /// Show a separate indicator for microphone/input volume.
  static const _showSeparateMicIndicator = BooleanField(defaultTo: false);

  /// How long the volume tooltip stays visible after a volume change.
  ///
  /// Set to zero to disable the tooltip.
  static const _tooltipOnVolumeChangeDuration = DurationField(defaultTo: Duration(milliseconds: 1500));
}
