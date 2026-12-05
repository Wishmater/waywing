// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'volume_config.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin VolumeServiceConfigI {
  @ConfigDocDefault<int>(100)
  /// Maximum volume percentage.
  int get maxVolume;

  @ConfigDocDefault<int>(5)
  /// Step size in percent for volume changes.
  int get volumeStep;

  @ConfigDocDefault<bool>(true)
  /// Group application volume controls by application instead of by stream.
  bool get groupByApplication;
}

class VolumeServiceConfig extends ConfigBaseI
    with VolumeServiceConfigI, VolumeServiceConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'maxVolume': VolumeServiceConfigBase._maxVolume,
      'volumeStep': VolumeServiceConfigBase._volumeStep,
      'groupByApplication': VolumeServiceConfigBase._groupByApplication,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final int maxVolume;
  @override
  final int volumeStep;
  @override
  final bool groupByApplication;

  VolumeServiceConfig({
    int? maxVolume,
    int? volumeStep,
    bool? groupByApplication,
  }) : maxVolume = maxVolume ?? 100,
       volumeStep = volumeStep ?? 5,
       groupByApplication = groupByApplication ?? true;

  factory VolumeServiceConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return VolumeServiceConfig(
      maxVolume: fields['maxVolume'],
      volumeStep: fields['volumeStep'],
      groupByApplication: fields['groupByApplication'],
    );
  }

  @override
  String toString() {
    return '''VolumeServiceConfig(
	maxVolume = $maxVolume,
	volumeStep = $volumeStep,
	groupByApplication = $groupByApplication
)''';
  }

  @override
  bool operator ==(covariant VolumeServiceConfig other) {
    return maxVolume == other.maxVolume &&
        volumeStep == other.volumeStep &&
        groupByApplication == other.groupByApplication;
  }

  @override
  int get hashCode =>
      Object.hashAll([maxVolume, volumeStep, groupByApplication]);
}

mixin VolumeConfigI {
  /// Maximum volume percentage for this Volume feather. Defaults to `VolumeService.maxVolume`.
  int? get maxVolume;

  /// Step size in percent for this Volume feather. Defaults to `VolumeService.volumeStep`.
  int? get volumeStep;

  @ConfigDocDefault<bool>(true)
  /// Show the volume percentage next to the volume icon.
  bool get showPercentageIndicator;

  @ConfigDocDefault<bool>(false)
  /// Show a separate indicator for microphone/input volume.
  bool get showSeparateMicIndicator;

  @ConfigDocDefault<Duration>(Duration(milliseconds: 1500))
  /// How long the volume tooltip stays visible after a volume change.
  ///
  /// Set to zero to disable the tooltip.
  Duration get tooltipOnVolumeChangeDuration;
}

class VolumeConfig extends ConfigBaseI with VolumeConfigI, VolumeConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'maxVolume': VolumeConfigBase._maxVolume,
      'volumeStep': VolumeConfigBase._volumeStep,
      'showPercentageIndicator': VolumeConfigBase._showPercentageIndicator,
      'showSeparateMicIndicator': VolumeConfigBase._showSeparateMicIndicator,
      'tooltipOnVolumeChangeDuration':
          VolumeConfigBase._tooltipOnVolumeChangeDuration,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final int? maxVolume;
  @override
  final int? volumeStep;
  @override
  final bool showPercentageIndicator;
  @override
  final bool showSeparateMicIndicator;
  @override
  final Duration tooltipOnVolumeChangeDuration;

  VolumeConfig({
    this.maxVolume,
    this.volumeStep,
    bool? showPercentageIndicator,
    bool? showSeparateMicIndicator,
    Duration? tooltipOnVolumeChangeDuration,
  }) : showPercentageIndicator = showPercentageIndicator ?? true,
       showSeparateMicIndicator = showSeparateMicIndicator ?? false,
       tooltipOnVolumeChangeDuration =
           tooltipOnVolumeChangeDuration ?? Duration(milliseconds: 1500);

  factory VolumeConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return VolumeConfig(
      maxVolume: fields['maxVolume'],
      volumeStep: fields['volumeStep'],
      showPercentageIndicator: fields['showPercentageIndicator'],
      showSeparateMicIndicator: fields['showSeparateMicIndicator'],
      tooltipOnVolumeChangeDuration: fields['tooltipOnVolumeChangeDuration'],
    );
  }

  @override
  String toString() {
    return '''VolumeConfig(
	maxVolume = $maxVolume,
	volumeStep = $volumeStep,
	showPercentageIndicator = $showPercentageIndicator,
	showSeparateMicIndicator = $showSeparateMicIndicator,
	tooltipOnVolumeChangeDuration = $tooltipOnVolumeChangeDuration
)''';
  }

  @override
  bool operator ==(covariant VolumeConfig other) {
    return maxVolume == other.maxVolume &&
        volumeStep == other.volumeStep &&
        showPercentageIndicator == other.showPercentageIndicator &&
        showSeparateMicIndicator == other.showSeparateMicIndicator &&
        tooltipOnVolumeChangeDuration == other.tooltipOnVolumeChangeDuration;
  }

  @override
  int get hashCode => Object.hashAll([
    maxVolume,
    volumeStep,
    showPercentageIndicator,
    showSeparateMicIndicator,
    tooltipOnVolumeChangeDuration,
  ]);
}
