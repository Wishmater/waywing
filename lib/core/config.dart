import "dart:convert";
import "dart:io";

import "package:config/config.dart";
import "package:config_gen/config_gen.dart";
import "package:dartx/dartx.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:path/path.dart" as path;
import "package:tronco/tronco.dart";
import "package:waywing/core/feather.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/core/service_registry.dart";
import "package:waywing/core/theme.dart";
import "package:waywing/core/wing.dart";
import "package:fz_icons/fz_icons.dart";
import "package:waywing/util/animation_utils.dart";
import "package:waywing/util/derived_value_notifier.dart";
import "package:waywing/util/logger.dart";
import "package:waywing/util/xdg_dirs.dart";
import "package:miga/miga.dart";
import "package:filo_windowing/filo_windowing.dart";

part "config.config.dart";

String get _dataHome {
  if (kDebugMode) {
    return path.join(Directory.current.path, ".local/share");
  } else {
    return dataHomeDir;
  }
}

String get _runtimeDir {
  if (kDebugMode) {
    return path.join(Directory.current.path, ".tmp");
  } else {
    return runtimeDir;
  }
}

Directory? _mainDataHomeDir;
Directory get mainDataHomeDir {
  if (_mainDataHomeDir == null) {
    _mainDataHomeDir = Directory(path.join(_dataHome, "waywing"));
    _mainDataHomeDir!.createSync(recursive: true);
  }
  return _mainDataHomeDir!;
}

Directory? _mainRuntimeDir;
Directory get mainRuntimeDir {
  if (_mainRuntimeDir == null) {
    _mainRuntimeDir = Directory(path.join(_runtimeDir, "waywing"));
    _mainRuntimeDir!.createSync(recursive: true);
  }
  return _mainRuntimeDir!;
}

final _logger = mainLogger.clone(properties: [LogType("Config")]);

MainConfig get mainConfig => _config;
late MainConfig _config;

typedef SchemaBuilder = BlockSchema Function();
typedef ConfigBuilder<Conf> = Conf Function(BlockData map);

/// Top-level configuration for the Waywing shell.
@Config(documentationName: "Main")
mixin MainConfigBase on MainConfigI {
  /// Name of the output as given by the compositor, used for root-level `Wings` and `Layer` blocks.
  ///
  /// `Monitor { id = ... }` blocks target an output explicitly. Root blocks use
  /// this value. Defaults to `null`, which lets the compositor pick the output.
  static const _defaultMonitor = StringField(nullable: true);

  /// Path to the Unix socket used by the Waywing control server.
  ///
  /// Defaults to `$XDG_RUNTIME_DIR/waywing/waywing.sock`.
  static const _socketPath = StringField(nullable: true);

  /// Whether to add a full-screen input barrier while a popover is open.
  static const _focusGrab = BooleanField(defaultTo: kReleaseMode);

  /// Whether containers focus themselves when the pointer enters and unfocus when it leaves.
  static const _focusContainerOnMouseOver = BooleanField(defaultTo: true);

  // TODO: 1 validate that at least 1 wing is added (at least warn, prefer hard error) (see #131)

  //===========================================================================
  // Animations
  //===========================================================================

  /// Master switch for motion and animations.
  static const _enableAnimations = BooleanField(defaultTo: true);

  /// Animation speed multiplier. Higher values make animations faster.
  static const _animationSpeed = DoubleNumberField(defaultTo: 1); // stiffness
  // TODO: 1 validate that these () are >=0 and maybe an upper bound as well (see #132)

  /// Animation damping multiplier. Higher values reduce oscillation.
  static const _animationDamping = DoubleNumberField(defaultTo: 1);

  /// How content that does not fit is animated: `clip` or `stretch`.
  static const _animationFitting = EnumField(AnimationFitting.values, defaultTo: AnimationFitting.clip);

  /// How switching between views is animated: `fadeThrough` or `slide`.
  static const _animationSwitching = EnumField(AnimationSwitching.values, defaultTo: AnimationSwitching.fadeThrough);

  late final motions = MaterialSpringMotionValues(
    // increasing damping will still speed and decreasing dambing will increase speed,
    // multiplying stiffness by damping causes damping changes to not affect speed as much.
    enableAnimations: enableAnimations, // TODO: 1 existing motion controllers keep the old value after config reload (see #38)
    stiffness: animationSpeed * animationDamping,
    damping: animationDamping,
  );

  //===========================================================================
  // Layer settings
  //===========================================================================

  /// Default for [LayerConfig.requestKeyboardFocus].
  ///
  /// Individual `Layer` blocks can override this.
  static const _defaultRequestKeyboardFocus = BooleanField(defaultTo: false);

  late final Map<String?, ValueListenable<EdgeInsets>> _exclusiveSizeByMonitor = _buildExclusiveSizes();
  late final Listenable exclusiveSizeChanges = Listenable.merge(_exclusiveSizeByMonitor.values);

  static final ValueListenable<EdgeInsets> _zeroExclusiveSize = ValueNotifier(EdgeInsets.zero);

  /// Space reserved by all wings of [monitor], across every layer.
  ValueListenable<EdgeInsets> exclusiveSizeForMonitor(String? monitor) =>
      _exclusiveSizeByMonitor[monitor] ?? _zeroExclusiveSize;

  //===========================================================================
  // Add config tables defined in other files
  //===========================================================================

  /// Logging configuration.
  @SchemaFieldAnnot()
  static const _Logging = LoggingConfig.staticSchema; // ignore: constant_identifier_names

  /// Theme configuration.
  @SchemaFieldAnnot()
  static const _Theme = ThemeConfig.staticSchema; // ignore: constant_identifier_names

  static Map<String, ({BlockSchema schema, dynamic Function(BlockData) from})> _getDynamicSchemaTables() => {
    // TODO: 1 validate that each of these is only added once (see #133)
    "Wings": (schema: FeathersContainer.schema, from: FeathersContainer.fromBlock),
    "Defaults": (schema: FeathersContainerBase.defaultsSchema, from: FeathersContainer.fromBlock),
    "Monitor": (schema: MonitorConfig.schema, from: MonitorConfig.fromBlock),
    "Layer": (schema: LayerConfig.schema, from: LayerConfig.fromBlock),
    ...serviceRegistry.getSchemaTables(),
  };
  FeathersContainer? get featherDefaults =>
      dynamicSchemas.firstOrNullWhere((e) => e.$1 == "Defaults")?.$2 as FeathersContainer?;

  //===========================================================================
  // Internal experimental options
  //===========================================================================

  /// Show debug tooltips describing how icons were resolved.
  static const _internalDebugIcons = BooleanField(defaultTo: false);

  //===========================================================================
  // Monitors, layers and wings
  //===========================================================================

  /// Every monitor, layer and wing after implicit groups have been filled in.
  late final List<Monitor> monitors = _buildMonitors();

  /// Every configured wing, across all monitors and layers.
  ///
  /// This is used for the global feather lifecycle, not for rendering.
  late final List<Wing> allWings = [for (final monitor in monitors) ...monitor.wings];

  Map<String?, ValueListenable<EdgeInsets>> _buildExclusiveSizes() {
    final result = <String?, ValueListenable<EdgeInsets>>{};
    for (final monitor in monitors) {
      final dependencies = [for (final wing in monitor.wings) wing.exclusiveSize];
      result[monitor.id] = DerivedValueNotifier(
        dependencies: dependencies,
        derive: () => dependencies.fold(EdgeInsets.zero, (a, b) => a + b.value),
      );
    }
    return result;
  }

  List<Monitor> _buildMonitors() {
    final monitorBuilders = <String?, _MonitorBuilder>{};
    final explicitMonitorCounts = <String?, int>{};
    final layerSourceCounts = <(String?, FiloLayer), int>{};
    var hasImplicitDefaultMonitor = false;

    _MonitorBuilder monitorBuilder(String? id) => monitorBuilders.putIfAbsent(id, () => _MonitorBuilder(id));

    void addWings(String? id, FiloLayer layer, List<(String, Object)> feathers) {
      if (feathers.isEmpty) return;
      layerSourceCounts.update((id, layer), (value) => value + 1, ifAbsent: () => 1);
      monitorBuilder(id).layer(layer).feathers.addAll(feathers);
    }

    void addLayer(String? id, LayerConfig config) {
      final raw = config.rawWings;
      if (raw.isEmpty) return;
      layerSourceCounts.update((id, config.layer), (value) => value + 1, ifAbsent: () => 1);
      final layer = monitorBuilder(id).layer(config.layer);
      final requestedFocus = config._requestKeyboardFocus;
      if (requestedFocus != null) {
        if (layer.requestKeyboardFocus != null && layer.requestKeyboardFocus != requestedFocus) {
          _logger.warning(
            "Layer '${config.layer.name}' on monitor ${id ?? "default"} sets requestKeyboardFocus more than once with "
            "different values. Keeping the first one (${layer.requestKeyboardFocus}).",
          );
        }
        layer.requestKeyboardFocus ??= requestedFocus;
      }
      layer.feathers.addAll(raw);
    }

    for (final entry in dynamicSchemas) {
      switch (entry.$1) {
        case "Wings":
          hasImplicitDefaultMonitor = true;
          addWings(defaultMonitor, FiloLayer.top, (entry.$2 as FeathersContainer).rawFeathers);
        case "Layer":
          hasImplicitDefaultMonitor = true;
          addLayer(defaultMonitor, entry.$2 as LayerConfig);
        case "Monitor":
          final monitorConfig = entry.$2 as MonitorConfig;
          final id = monitorConfig.id;
          explicitMonitorCounts.update(id, (value) => value + 1, ifAbsent: () => 1);
          for (final child in monitorConfig.dynamicSchemas) {
            switch (child.$1) {
              case "Wings":
                addWings(id, FiloLayer.top, (child.$2 as FeathersContainer).rawFeathers);
              case "Layer":
                addLayer(id, child.$2 as LayerConfig);
            }
          }
      }
    }

    for (final entry in explicitMonitorCounts.entries) {
      final declared = entry.value + (entry.key == defaultMonitor && hasImplicitDefaultMonitor ? 1 : 0);
      if (declared > 1) {
        _logger.warning(
          "Monitor ${entry.key ?? "default"} is declared more than once. Merging its Wings and Layers.",
        );
      }
    }

    for (final entry in layerSourceCounts.entries) {
      if (entry.value > 1) {
        _logger.warning(
          "Layer '${entry.key.$2.name}' is declared more than once on monitor ${entry.key.$1 ?? "default"}. "
          "Merging its Wings.",
        );
      }
    }

    final result = <Monitor>[];
    for (final builder in monitorBuilders.values) {
      final layers = <Layer>[];
      for (final layerBuilder in builder.layers.values) {
        final wingEntries = <(String, Object)>[];
        for (final feather in layerBuilder.feathers) {
          if (featherRegistry.isWing(feather.$1)) {
            wingEntries.add(feather);
          } else {
            _logger.error(
              "'${feather.$1}' is a Feather, but only Wings can be added directly to 'Wings'. Skipping it. "
              "Put it inside another Wing (for example Bar, Drawer, Modal or Notifications) instead.",
            );
          }
        }

        final prefix = _wingIdPrefix(builder.id, layerBuilder.layer);
        final wings = getFeatherInstancesStatic<Wing>(wingEntries, prefix);
        if (wings.isEmpty) continue;
        for (final wing in wings) {
          wing.monitor = builder.id;
        }
        layers.add(
          Layer(
            layer: layerBuilder.layer,
            wings: wings,
            requestKeyboardFocus: layerBuilder.requestKeyboardFocus ?? defaultRequestKeyboardFocus,
          ),
        );
      }
      if (layers.isNotEmpty) {
        result.add(Monitor(id: builder.id, layers: layers));
      }
    }
    return result;
  }

  String? _wingIdPrefix(String? monitor, FiloLayer layer) {
    if (monitor == defaultMonitor && layer == FiloLayer.top) return null;
    if (layer == FiloLayer.top) return "monitor@$monitor";
    if (monitor == defaultMonitor) return "layer@${layer.name}";
    return "monitor@$monitor.layer@${layer.name}";
  }
}

class _MonitorBuilder {
  _MonitorBuilder(this.id);

  final String? id;
  final Map<FiloLayer, _LayerBuilder> layers = {};

  _LayerBuilder layer(FiloLayer layer) => layers.putIfAbsent(layer, () => _LayerBuilder(layer));
}

class _LayerBuilder {
  _LayerBuilder(this.layer);

  final FiloLayer layer;
  bool? requestKeyboardFocus;
  final List<(String, Object)> feathers = [];
}

/// A runtime monitor grouping one or more layer surfaces.
class Monitor {
  Monitor({required this.id, required this.layers});

  /// Output name the layers are placed on, or `null` for the compositor's
  /// default output.
  final String? id;

  /// Layer surfaces on this monitor, in declaration order.
  final List<Layer> layers;

  /// Every wing on this monitor, in declaration order across all its layers.
  late final List<Wing> wings = [for (final layer in layers) ...layer.wings];
}

/// A runtime layer surface with the wings it renders.
class Layer {
  Layer({required this.layer, required this.wings, required this.requestKeyboardFocus});

  final FiloLayer layer;
  final List<Wing> wings;
  final bool requestKeyboardFocus;
}

/// One layer surface in the configuration.
///
/// `Wings` may be repeated and are merged into this layer.
@Config(documentationName: "Layer")
mixin LayerConfigBase on LayerConfigI {
  /// Layer where this surface is rendered: `background`, `bottom`, `top` or `overlay`.
  static const _layer = EnumField(FiloLayer.values, defaultTo: FiloLayer.top);

  /// Whether this layer may request keyboard focus.
  ///
  /// Defaults to `defaultRequestKeyboardFocus`.
  static const __requestKeyboardFocus = BooleanField(nullable: true);

  /// Whether this layer may request keyboard focus, resolved against the global default.
  bool get requestKeyboardFocus => _requestKeyboardFocus ?? mainConfig.defaultRequestKeyboardFocus;

  static Map<String, ({BlockSchema schema, dynamic Function(BlockData) from})> _getDynamicSchemaTables() => {
    "Wings": (schema: FeathersContainer.schema, from: FeathersContainer.fromBlock),
  };

  List<(String, Object)> get rawWings => [
    for (final entry in dynamicSchemas)
      if (entry.$1 == "Wings") ...(entry.$2 as FeathersContainer).rawFeathers,
  ];
}

/// One monitor's configuration.
///
/// `Wings` may be repeated, and `Layer` blocks can be nested. Anything that is
/// not declared explicitly is filled in using [MainConfigBase.defaultMonitor]
/// and the default `top` layer.
@Config(documentationName: "Monitor")
mixin MonitorConfigBase on MonitorConfigI {
  /// Output name for this monitor. Defaults to `defaultMonitor`, falling back
  /// to the compositor's default output when both are unset.
  static const __id = StringField(nullable: true);

  /// Output name, resolved against [MainConfigBase.defaultMonitor], or `null`
  /// for the compositor's default output.
  String? get id => _id ?? mainConfig.defaultMonitor;

  static Map<String, ({BlockSchema schema, dynamic Function(BlockData) from})> _getDynamicSchemaTables() => {
    "Wings": (schema: FeathersContainer.schema, from: FeathersContainer.fromBlock),
    "Layer": (schema: LayerConfig.schema, from: LayerConfig.fromBlock),
  };
}

/// Container for the `Wings` and `Defaults` blocks.
@Config(documentationName: "Wings & Defaults")
mixin FeathersContainerBase on FeathersContainerI {
  static Map<String, ({BlockSchema schema, dynamic Function(BlockData) from})> _getDynamicSchemaTables() =>
      featherRegistry.getDynamicFeathersSchemas();

  /// Schema for the `Defaults` block.
  ///
  /// Defaults are partial overlays, so a feather block there only overrides
  /// the fields it sets. Unlike [FeathersContainer.schema], required fields
  /// such as `Image.path` do not have to be repeated.
  static BlockSchema get defaultsSchema => LazySchema(
    blocksGetter: () => featherRegistry.getDynamicFeathersSchemas().map(
      (name, registration) => MapEntry(name, _OptionalFieldsSchema(registration.schema)),
    ),
    canBeMissingSchemasGetter: () => featherRegistry.getDynamicFeathersSchemas().keys.toSet(),
  );

  List<(String, Object)> get rawFeathers => dynamicSchemas;

  List<T> getFeatherInstances<T extends Feather>(String? uniqueIdPrefix) {
    return getFeatherInstancesStatic<T>(rawFeathers, uniqueIdPrefix);
  }
}

/// Applies [inner] normally, but drops missing-required-field errors.
///
/// Used for blocks inside `Defaults`, where a missing field means "do not
/// override" instead of "invalid config". Every other validation, including
/// the values of the fields that are present, still runs.
class _OptionalFieldsSchema extends BlockSchema {
  const _OptionalFieldsSchema(this.inner);

  final BlockSchema inner;

  @override
  void apply(String key, BlockData response, BlockValue values, List<EvaluationError> errors) {
    final innerErrors = <EvaluationError>[];
    inner.apply(key, response, values, innerErrors);
    errors.addAll(innerErrors.where((error) => error is! RequiredKeyIsMissing));
  }
}

List<T> getFeatherInstancesStatic<T extends Feather>(
  List<(String, Object)> feathers,
  String? uniqueIdPrefix,
) {
  final result = <T>[];
  final counter = <String, int>{};
  for (final e in feathers) {
    final featherName = e.$1;
    final i = (counter[featherName] ?? -1) + 1;
    counter[featherName] = i;

    final config = e.$2 as BlockData;
    final uniqueId = uniqueIdPrefix != null ? "$uniqueIdPrefix.$featherName[$i]" : "$featherName[$i]";
    final feather = featherRegistry.getFeatherInstance(featherName, uniqueId, config) as T;
    result.add(feather);
  }
  return result;
}

Future<MainConfig> reloadConfig(String content, [String? filepath]) async {
  final result = ConfigurationParser().parseFromString(
    content,
    schema: MainConfig.schema,
  );
  SourceCode sourceCode = SourceCodeString(content);
  if (filepath != null) {
    sourceCode = NamedSourceCode(filepath, sourceCode);
  }
  // TODO: 0 handle config errors properly instead of throwing UnimplementedError (see #75)
  switch (result) {
    case EvaluationParseError():
      final diagnostic = ParseErrorsDiagnostic(result.errors, sourceCode);
      _logger.log(Level.fatal, "Read config\n$diagnostic");
      // TODO: 0 on parse error load the last good/default config and notify (see #75)
      throw UnimplementedError();
    case EvaluationValidationError():
      final diagnostic = EvaluationErrorsDiagnostic(result.errors, sourceCode);
      _logger.log(Level.fatal, "Read config\n$diagnostic");
      _logger.log(Level.debug, _toPrettyJson(result.values));
      // TODO: 0 on evaluation error keep usable defaults and notify errors (see #75)
      throw UnimplementedError();
    case EvaluationSuccess():
      _logger.log(Level.info, "Read config EvaluationSuccess");
      _logger.log(Level.trace, _toPrettyJson(result.values));
      _config = MainConfig.fromBlock(result.values);
      updateLoggerConfig(_config.logging);
      SymbolIcon.defaultFlutterFill = _config.theme.iconFlutterFill;
      SymbolIcon.defaultFlutterWeight = _config.theme.iconFlutterWeight;
      SymbolIcon.defaultFlutterVariation = _config.theme.iconFlutterVariation.variation;
      FzIcon.defaultIconPriority = _config.theme.iconPriority;
      FzIcon.defaultShowDebugTooltip = _config.internalDebugIcons;
      return _config;
  }
}

late final String? customConfigPath;
String getConfigurationFilePath() {
  if (customConfigPath != null) {
    return customConfigPath!;
  } else {
    return path.joinAll([configDir, "waywing", "config"]);
  }
}

String getConfigurationDirectoryPath() {
  if (customConfigPath != null) {
    try {
      return File(customConfigPath!).parent.path;
    } catch (_) {}
  }
  return path.joinAll([configDir, "waywing"]);
}

Future<String> getConfigurationString() async {
  final file = File(getConfigurationFilePath());
  if (await file.exists()) {
    return file.readAsString();
  } else {
    return defaultConfig;
  }
}

// TODO: 0 RELEASE ship a sensible default config (see #76)
const String defaultConfig = """
  # TODO: 0 add a sensible initial config (see #76)
""";

dynamic _toPrettyJson(dynamic values) {
  const encoder = JsonEncoder.withIndent("    ");
  values = _sanitizeForJson(values);
  return encoder.convert(values);
}

dynamic _sanitizeForJson(dynamic e) {
  if (e == null) return e;
  if (e is num) return e;
  if (e is List) return e.map(_sanitizeForJson).toList();
  if (e is Map) return e.mapValues((entry) => _sanitizeForJson(entry.value));
  if (e is BlockData) {
    final fields = e.fields.map((k, v) => MapEntry(k.value, _sanitizeForJson(v)));
    final blocks = {for (final block in e.blocks) block.$1.value: _sanitizeForJson(block.$2)};
    fields.addAll(blocks);
    return fields;
  }
  return e.toString();
}

class EmptyConfig {
  const EmptyConfig();

  factory EmptyConfig.fromMap(dynamic _) {
    return EmptyConfig();
  }

  static Schema get schema => Schema();
}

class ParseErrorsDiagnostic extends Diagnostic {
  late final ParseErrorDiagnostic mainError;

  @override
  late final List<ParseErrorDiagnostic> related;

  ParseErrorsDiagnostic(List<ParseError> errors, SourceCode source) {
    if (errors.isEmpty) {
      throw ArgumentError("empty errors", "errors");
    }
    mainError = ParseErrorDiagnostic(errors.first, source);
    related = errors.sublist(1).map((e) => ParseErrorDiagnostic(e, source)).toList();
  }

  @override
  Object? get code => mainError.code;

  @override
  Diagnostic? get diagnosticSource => mainError.diagnosticSource;

  @override
  String display() {
    return mainError.display();
  }

  @override
  String? get help => mainError.help;

  @override
  Iterable<LabeledSourceSpan>? get labels => mainError.labels;

  @override
  SourceCode? get sourceCode => mainError.sourceCode;

  @override
  String? get url => mainError.url;
}

class ParseErrorDiagnostic extends Diagnostic {
  final ParseError error;

  @override
  final SourceCode sourceCode;

  ParseErrorDiagnostic(this.error, this.sourceCode);

  @override
  Object? get code => null;

  @override
  Diagnostic? get diagnosticSource => null;

  @override
  String display() => error.toString();

  @override
  String? get help =>
      "The file has a syntax error and was unable to be parsed. Refer to the documentation for more info";

  @override
  Iterable<LabeledSourceSpan>? get labels sync* {
    yield LabeledSourceSpan(
      "here",
      error.token.pos?.startOffset ?? 0,
      error.token.pos?.length ?? 0,
      true,
    );
  }

  @override
  Iterable<Diagnostic>? get related => null;

  @override
  String? get url => null;
}

class EvaluationErrorsDiagnostic extends Diagnostic {
  late final EvaluationErrorDiagnostic mainError;

  @override
  late final List<EvaluationErrorDiagnostic> related;

  EvaluationErrorsDiagnostic(List<EvaluationError> errors, SourceCode source) {
    if (errors.isEmpty) {
      throw ArgumentError("empty errors", "errors");
    }
    mainError = EvaluationErrorDiagnostic(errors.first, source);
    related = errors.sublist(1).map((e) => EvaluationErrorDiagnostic(e, source)).toList();
  }

  @override
  Object? get code => mainError.code;

  @override
  Diagnostic? get diagnosticSource => mainError.diagnosticSource;

  @override
  String display() {
    return mainError.display();
  }

  @override
  String? get help => mainError.help;

  @override
  Iterable<LabeledSourceSpan>? get labels => mainError.labels;

  @override
  SourceCode? get sourceCode => mainError.sourceCode;

  @override
  String? get url => mainError.url;
}

class EvaluationErrorDiagnostic extends Diagnostic {
  EvaluationError error;

  @override
  SourceCode sourceCode;

  EvaluationErrorDiagnostic(this.error, this.sourceCode);

  @override
  Object? get code => null;

  @override
  Diagnostic? get diagnosticSource => null;

  @override
  String display() => error.error();

  @override
  String? get help => error.help();

  @override
  Iterable<LabeledSourceSpan>? get labels sync* {
    switch (error) {
      case DuplicatedKeyError error:
        yield LabeledSourceSpan("first key", error.first.startOffset, error.first.length);
        yield LabeledSourceSpan("second key", error.second.startOffset, error.second.length);
      case KeyNotInSchemaError error:
        yield LabeledSourceSpan(null, error.position.startOffset, error.position.length);
      case InfixOperationError error:
        yield LabeledSourceSpan(null, error.position.startOffset, error.position.length);
      case ConflictTypeError error:
        yield LabeledSourceSpan(null, error.position.startOffset, error.position.length);
      case ValidationError error:
        for (final position in error.positions) {
          yield LabeledSourceSpan(null, position.startOffset, position.length);
        }
      case RequiredKeyIsMissing error:
        if (error.blockPosition != null) {
          yield LabeledSourceSpan(null, error.blockPosition!.startOffset, error.blockPosition!.length);
        }
      case CustomEvaluationError():
        return;
    }
  }

  @override
  Iterable<Diagnostic>? get related => null;

  @override
  String? get url => null;
}
