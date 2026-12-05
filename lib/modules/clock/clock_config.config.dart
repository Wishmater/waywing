// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'clock_config.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin ClockConfigI {
  @ConfigDocDefault<bool>(false)
  /// Use 24-hour time (for example `13:30`) instead of 12-hour time with AM/PM.
  bool get use24HourFormat;
}

class ClockConfig extends ConfigBaseI with ClockConfigI, ClockConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {'use24HourFormat': ClockConfigBase._use24HourFormat},
  );

  static BlockSchema get schema => staticSchema;

  @override
  final bool use24HourFormat;

  ClockConfig({bool? use24HourFormat})
    : use24HourFormat = use24HourFormat ?? false;

  factory ClockConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return ClockConfig(use24HourFormat: fields['use24HourFormat']);
  }

  @override
  String toString() {
    return '''ClockConfig(
	use24HourFormat = $use24HourFormat
)''';
  }

  @override
  bool operator ==(covariant ClockConfig other) {
    return use24HourFormat == other.use24HourFormat;
  }

  @override
  int get hashCode => Object.hashAll([use24HourFormat]);
}
