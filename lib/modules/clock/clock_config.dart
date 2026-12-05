import "package:config/config.dart";
import "package:config_gen/config_gen.dart";

part "clock_config.config.dart";

/// Clock display.
@Config(documentationName: "Clock")
mixin ClockConfigBase on ClockConfigI {
  /// Use 24-hour time (for example `13:30`) instead of 12-hour time with AM/PM.
  static const _use24HourFormat = BooleanField(defaultTo: false);
}
