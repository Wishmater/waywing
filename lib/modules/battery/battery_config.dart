import "package:config/config.dart";
import "package:config_gen/config_gen.dart";
import "package:waywing/util/config_fields.dart";

part "battery_config.config.dart";

/// Battery status and power profile indicator.
@Config(documentationName: "Battery")
mixin BatteryConfigBase {
  /// Play a pulse animation in the battery to call the user's attention.
  static const _enablePulse = BooleanField(defaultTo: true);

  /// Enable power profile functionality.
  ///
  /// This option only matters if power-profiles-daemon is installed. Otherwise
  /// the profile service is disabled regardless.
  static const _enableProfile = BooleanField(defaultTo: true);

  /// Automatically switch power profiles based on the battery level. Currently not implemented.
  static const _automaticProfileSwitching = BooleanField(defaultTo: true);

  /// Power profile to use below `profileThreshold`. Currently not implemented.
  static const _saverProfile = StringField(defaultTo: "power-saver");

  /// Power profile to use above `profileThreshold`. Currently not implemented.
  static const _normalProfile = StringField(defaultTo: "balanced");

  /// Battery percentage below which the saver profile is selected. Currently not implemented.
  static const _profileThreshold = DoubleNumberField(defaultTo: 30, validator: _profileThresholdValidator);

  static ValidatorResult<double> _profileThresholdValidator(double v, Position position) {
    if (v > 0 && v <= 100) {
      return ValidatorSuccess();
    }
    return ValidatorError(MyValError("Battery threshold must be between 0 and 100, but was $v", position));
  }

  /// Color of the lightning icon that indicates the battery is charging.
  static const _lightningColor = ColorField(defaultTo: MyColor(0xFFFFC107));
}

/// Battery and power profile service.
@Config(documentationName: "BatteryService")
mixin BatteryServiceConfigBase {
  /// Use a mock implementation for development only.
  static const _useMock = BooleanField(defaultTo: false);
}
