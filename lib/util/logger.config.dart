// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'logger.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin LoggingConfigI {
  @ConfigDocDefault<Level>((kDebugMode ? Level.trace : Level.info))
  /// Minimum level for log messages not covered by `typeLevelFilters`.
  Level get levelFilter;

  @ConfigDocDefault<Map<String, Level>>(<String, Level>{})
  /// Per-logger level overrides, keyed by logger type name.
  Map<String, Level> get typeLevelFilters;

  /// File path to write logs to. When unset, logs are not written to a file.
  String? get outputPath;
}

class LoggingConfig extends ConfigBaseI with LoggingConfigI, LoggingConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'levelFilter': LoggingConfigBase._levelFilter,
      'typeLevelFilters': LoggingConfigBase._typeLevelFilters,
      'outputPath': LoggingConfigBase._outputPath,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final Level levelFilter;
  @override
  final Map<String, Level> typeLevelFilters;
  @override
  final String? outputPath;

  LoggingConfig({
    Level? levelFilter,
    Map<String, Level>? typeLevelFilters,
    this.outputPath,
  }) : levelFilter = levelFilter ?? (kDebugMode ? Level.trace : Level.info),
       typeLevelFilters = typeLevelFilters ?? <String, Level>{};

  factory LoggingConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return LoggingConfig(
      levelFilter: fields['levelFilter'],
      typeLevelFilters: fields['typeLevelFilters'],
      outputPath: fields['outputPath'],
    );
  }

  @override
  String toString() {
    return '''LoggingConfig(
	levelFilter = $levelFilter,
	typeLevelFilters = $typeLevelFilters,
	outputPath = $outputPath
)''';
  }

  @override
  bool operator ==(covariant LoggingConfig other) {
    return levelFilter == other.levelFilter &&
        typeLevelFilters == other.typeLevelFilters &&
        outputPath == other.outputPath;
  }

  @override
  int get hashCode =>
      Object.hashAll([levelFilter, typeLevelFilters, outputPath]);
}
