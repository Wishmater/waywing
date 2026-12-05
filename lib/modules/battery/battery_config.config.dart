// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'battery_config.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin BatteryConfigI {
  @ConfigDocDefault<bool>(true)
  /// Play a pulse animation in the battery to call the user's attention.
  bool get enablePulse;

  @ConfigDocDefault<bool>(true)
  /// Enable power profile functionality.
  ///
  /// This option only matters if power-profiles-daemon is installed. Otherwise
  /// the profile service is disabled regardless.
  bool get enableProfile;

  @ConfigDocDefault<bool>(true)
  /// Automatically switch power profiles based on the battery level. Currently not implemented.
  bool get automaticProfileSwitching;

  @ConfigDocDefault<String>("power-saver")
  /// Power profile to use below `profileThreshold`. Currently not implemented.
  String get saverProfile;

  @ConfigDocDefault<String>("balanced")
  /// Power profile to use above `profileThreshold`. Currently not implemented.
  String get normalProfile;

  @ConfigDocDefault<double>(30)
  /// Battery percentage below which the saver profile is selected. Currently not implemented.
  double get profileThreshold;

  @ConfigDocDefault<MyColor>(MyColor(0xFFFFC107))
  /// Color of the lightning icon that indicates the battery is charging.
  MyColor get lightningColor;
}

class BatteryConfig extends ConfigBaseI with BatteryConfigI, BatteryConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'enablePulse': BatteryConfigBase._enablePulse,
      'enableProfile': BatteryConfigBase._enableProfile,
      'automaticProfileSwitching': BatteryConfigBase._automaticProfileSwitching,
      'saverProfile': BatteryConfigBase._saverProfile,
      'normalProfile': BatteryConfigBase._normalProfile,
      'profileThreshold': BatteryConfigBase._profileThreshold,
      'lightningColor': BatteryConfigBase._lightningColor,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final bool enablePulse;
  @override
  final bool enableProfile;
  @override
  final bool automaticProfileSwitching;
  @override
  final String saverProfile;
  @override
  final String normalProfile;
  @override
  final double profileThreshold;
  @override
  final MyColor lightningColor;

  BatteryConfig({
    bool? enablePulse,
    bool? enableProfile,
    bool? automaticProfileSwitching,
    String? saverProfile,
    String? normalProfile,
    double? profileThreshold,
    MyColor? lightningColor,
  }) : enablePulse = enablePulse ?? true,
       enableProfile = enableProfile ?? true,
       automaticProfileSwitching = automaticProfileSwitching ?? true,
       saverProfile = saverProfile ?? "power-saver",
       normalProfile = normalProfile ?? "balanced",
       profileThreshold = profileThreshold ?? 30,
       lightningColor = lightningColor ?? MyColor(0xFFFFC107);

  factory BatteryConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return BatteryConfig(
      enablePulse: fields['enablePulse'],
      enableProfile: fields['enableProfile'],
      automaticProfileSwitching: fields['automaticProfileSwitching'],
      saverProfile: fields['saverProfile'],
      normalProfile: fields['normalProfile'],
      profileThreshold: fields['profileThreshold'],
      lightningColor: fields['lightningColor'],
    );
  }

  @override
  String toString() {
    return '''BatteryConfig(
	enablePulse = $enablePulse,
	enableProfile = $enableProfile,
	automaticProfileSwitching = $automaticProfileSwitching,
	saverProfile = $saverProfile,
	normalProfile = $normalProfile,
	profileThreshold = $profileThreshold,
	lightningColor = $lightningColor
)''';
  }

  @override
  bool operator ==(covariant BatteryConfig other) {
    return enablePulse == other.enablePulse &&
        enableProfile == other.enableProfile &&
        automaticProfileSwitching == other.automaticProfileSwitching &&
        saverProfile == other.saverProfile &&
        normalProfile == other.normalProfile &&
        profileThreshold == other.profileThreshold &&
        lightningColor == other.lightningColor;
  }

  @override
  int get hashCode => Object.hashAll([
    enablePulse,
    enableProfile,
    automaticProfileSwitching,
    saverProfile,
    normalProfile,
    profileThreshold,
    lightningColor,
  ]);
}

mixin BatteryServiceConfigI {
  @ConfigDocDefault<bool>(false)
  /// Use a mock implementation for development only.
  bool get useMock;
}

class BatteryServiceConfig extends ConfigBaseI
    with BatteryServiceConfigI, BatteryServiceConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {'useMock': BatteryServiceConfigBase._useMock},
  );

  static BlockSchema get schema => staticSchema;

  @override
  final bool useMock;

  BatteryServiceConfig({bool? useMock}) : useMock = useMock ?? false;

  factory BatteryServiceConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return BatteryServiceConfig(useMock: fields['useMock']);
  }

  @override
  String toString() {
    return '''BatteryServiceConfig(
	useMock = $useMock
)''';
  }

  @override
  bool operator ==(covariant BatteryServiceConfig other) {
    return useMock == other.useMock;
  }

  @override
  int get hashCode => Object.hashAll([useMock]);
}
