// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'config.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin MainConfigI {
  /// Name of the output as given by the compositor, used for root-level `Wings` and `Layer` blocks.
  ///
  /// `Monitor { id = ... }` blocks target an output explicitly. Root blocks use
  /// this value. Defaults to `null`, which lets the compositor pick the output.
  String? get defaultMonitor;

  /// Path to the Unix socket used by the Waywing control server.
  ///
  /// Defaults to `$XDG_RUNTIME_DIR/waywing/waywing.sock`.
  String? get socketPath;

  @ConfigDocDefault<bool>(kReleaseMode)
  /// Whether to add a full-screen input barrier while a popover is open.
  bool get focusGrab;

  @ConfigDocDefault<bool>(true)
  /// Whether containers focus themselves when the pointer enters and unfocus when it leaves.
  bool get focusContainerOnMouseOver;

  @ConfigDocDefault<bool>(true)
  /// Master switch for motion and animations.
  bool get enableAnimations;

  @ConfigDocDefault<double>(1)
  /// Animation speed multiplier. Higher values make animations faster.
  double get animationSpeed;

  @ConfigDocDefault<double>(1)
  /// Animation damping multiplier. Higher values reduce oscillation.
  double get animationDamping;

  @ConfigDocDefault<AnimationFitting>(AnimationFitting.clip)
  /// How content that does not fit is animated: `clip` or `stretch`.
  AnimationFitting get animationFitting;

  @ConfigDocDefault<AnimationSwitching>(AnimationSwitching.fadeThrough)
  /// How switching between views is animated: `fadeThrough` or `slide`.
  AnimationSwitching get animationSwitching;

  @ConfigDocDefault<bool>(false)
  /// Default for [LayerConfig.requestKeyboardFocus].
  ///
  /// Individual `Layer` blocks can override this.
  bool get defaultRequestKeyboardFocus;

  @ConfigDocDefault<bool>(false)
  /// Show debug tooltips describing how icons were resolved.
  bool get internalDebugIcons;

  /// Logging configuration.
  LoggingConfig get logging;

  /// Theme configuration.
  ThemeConfig get theme;
  List<(String, Object)> get dynamicSchemas;
}

class MainConfig extends ConfigBaseI with MainConfigI, MainConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    blocks: {
      'Logging': MainConfigBase._Logging,
      'Theme': MainConfigBase._Theme,
    },
    canBeMissingSchemas: {},
    fields: {
      'defaultMonitor': MainConfigBase._defaultMonitor,
      'socketPath': MainConfigBase._socketPath,
      'focusGrab': MainConfigBase._focusGrab,
      'focusContainerOnMouseOver': MainConfigBase._focusContainerOnMouseOver,
      'enableAnimations': MainConfigBase._enableAnimations,
      'animationSpeed': MainConfigBase._animationSpeed,
      'animationDamping': MainConfigBase._animationDamping,
      'animationFitting': MainConfigBase._animationFitting,
      'animationSwitching': MainConfigBase._animationSwitching,
      'defaultRequestKeyboardFocus':
          MainConfigBase._defaultRequestKeyboardFocus,
      'internalDebugIcons': MainConfigBase._internalDebugIcons,
    },
  );

  static BlockSchema get schema => LazySchema(
    blocksGetter: () => {
      ...staticSchema.blocks,
      ...MainConfigBase._getDynamicSchemaTables().map(
        (k, v) => MapEntry(k, v.schema),
      ),
    },
    fields: staticSchema.fields,
    validator: staticSchema.validator,
    ignoreNotInSchema: staticSchema.ignoreNotInSchema,
    canBeMissingSchemasGetter: () => <String>{
      ...staticSchema.canBeMissingSchemas,
      ...MainConfigBase._getDynamicSchemaTables().keys,
    },
  );

  @override
  final List<(String, Object)> dynamicSchemas;

  @override
  final String? defaultMonitor;
  @override
  final String? socketPath;
  @override
  final bool focusGrab;
  @override
  final bool focusContainerOnMouseOver;
  @override
  final bool enableAnimations;
  @override
  final double animationSpeed;
  @override
  final double animationDamping;
  @override
  final AnimationFitting animationFitting;
  @override
  final AnimationSwitching animationSwitching;
  @override
  final bool defaultRequestKeyboardFocus;
  @override
  final bool internalDebugIcons;

  @override
  final LoggingConfig logging;
  @override
  final ThemeConfig theme;

  MainConfig({
    this.defaultMonitor,
    this.socketPath,
    bool? focusGrab,
    bool? focusContainerOnMouseOver,
    bool? enableAnimations,
    double? animationSpeed,
    double? animationDamping,
    AnimationFitting? animationFitting,
    AnimationSwitching? animationSwitching,
    bool? defaultRequestKeyboardFocus,
    bool? internalDebugIcons,
    required this.logging,
    required this.theme,
    required this.dynamicSchemas,
  }) : focusGrab = focusGrab ?? kReleaseMode,
       focusContainerOnMouseOver = focusContainerOnMouseOver ?? true,
       enableAnimations = enableAnimations ?? true,
       animationSpeed = animationSpeed ?? 1,
       animationDamping = animationDamping ?? 1,
       animationFitting = animationFitting ?? AnimationFitting.clip,
       animationSwitching =
           animationSwitching ?? AnimationSwitching.fadeThrough,
       defaultRequestKeyboardFocus = defaultRequestKeyboardFocus ?? false,
       internalDebugIcons = internalDebugIcons ?? false;

  factory MainConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );

    final dynamicSchemas = <(String, Object)>[];
    final schemas = MainConfigBase._getDynamicSchemaTables();

    for (final block in data.blocks) {
      final key = block.$1.value;
      if (!schemas.containsKey(key)) {
        continue;
      }
      dynamicSchemas.add((key, schemas[key]!.from(block.$2)));
    }

    return MainConfig(
      dynamicSchemas: dynamicSchemas,
      defaultMonitor: fields['defaultMonitor'],
      socketPath: fields['socketPath'],
      focusGrab: fields['focusGrab'],
      focusContainerOnMouseOver: fields['focusContainerOnMouseOver'],
      enableAnimations: fields['enableAnimations'],
      animationSpeed: fields['animationSpeed'],
      animationDamping: fields['animationDamping'],
      animationFitting: fields['animationFitting'],
      animationSwitching: fields['animationSwitching'],
      defaultRequestKeyboardFocus: fields['defaultRequestKeyboardFocus'],
      internalDebugIcons: fields['internalDebugIcons'],
      logging: LoggingConfig.fromBlock(data.firstBlockWith('Logging')!),
      theme: ThemeConfig.fromBlock(data.firstBlockWith('Theme')!),
    );
  }

  @override
  String toString() {
    return '''MainConfig(
	defaultMonitor = $defaultMonitor,
	socketPath = $socketPath,
	focusGrab = $focusGrab,
	focusContainerOnMouseOver = $focusContainerOnMouseOver,
	enableAnimations = $enableAnimations,
	animationSpeed = $animationSpeed,
	animationDamping = $animationDamping,
	animationFitting = $animationFitting,
	animationSwitching = $animationSwitching,
	defaultRequestKeyboardFocus = $defaultRequestKeyboardFocus,
	internalDebugIcons = $internalDebugIcons,
	logging = ${logging.toString().split("\n").join("\n\t")},
	theme = ${theme.toString().split("\n").join("\n\t")},
	dynamicSchemas = ${dynamicSchemas.toString().split("\n").join("\n\t")}
)''';
  }

  @override
  bool operator ==(covariant MainConfig other) {
    return defaultMonitor == other.defaultMonitor &&
        socketPath == other.socketPath &&
        focusGrab == other.focusGrab &&
        focusContainerOnMouseOver == other.focusContainerOnMouseOver &&
        enableAnimations == other.enableAnimations &&
        animationSpeed == other.animationSpeed &&
        animationDamping == other.animationDamping &&
        animationFitting == other.animationFitting &&
        animationSwitching == other.animationSwitching &&
        defaultRequestKeyboardFocus == other.defaultRequestKeyboardFocus &&
        internalDebugIcons == other.internalDebugIcons &&
        logging == other.logging &&
        theme == other.theme &&
        configListEqual(dynamicSchemas, other.dynamicSchemas);
  }

  @override
  int get hashCode => Object.hashAll([
    defaultMonitor,
    socketPath,
    focusGrab,
    focusContainerOnMouseOver,
    enableAnimations,
    animationSpeed,
    animationDamping,
    animationFitting,
    animationSwitching,
    defaultRequestKeyboardFocus,
    internalDebugIcons,
    logging,
    theme,
    dynamicSchemas,
  ]);
}

mixin LayerConfigI {
  @ConfigDocDefault<FiloLayer>(FiloLayer.top)
  /// Layer where this surface is rendered: `background`, `bottom`, `top` or `overlay`.
  FiloLayer get layer;

  /// Whether this layer may request keyboard focus.
  ///
  /// Defaults to `defaultRequestKeyboardFocus`.
  bool? get _requestKeyboardFocus;
  List<(String, Object)> get dynamicSchemas;
}

class LayerConfig extends ConfigBaseI with LayerConfigI, LayerConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'layer': LayerConfigBase._layer,
      'requestKeyboardFocus': LayerConfigBase.__requestKeyboardFocus,
    },
  );

  static BlockSchema get schema => LazySchema(
    blocksGetter: () => {
      ...staticSchema.blocks,
      ...LayerConfigBase._getDynamicSchemaTables().map(
        (k, v) => MapEntry(k, v.schema),
      ),
    },
    fields: staticSchema.fields,
    validator: staticSchema.validator,
    ignoreNotInSchema: staticSchema.ignoreNotInSchema,
    canBeMissingSchemasGetter: () => <String>{
      ...staticSchema.canBeMissingSchemas,
      ...LayerConfigBase._getDynamicSchemaTables().keys,
    },
  );

  @override
  final List<(String, Object)> dynamicSchemas;

  @override
  final FiloLayer layer;
  @override
  final bool? _requestKeyboardFocus;

  LayerConfig({
    FiloLayer? layer,
    bool? requestKeyboardFocus,
    required this.dynamicSchemas,
  }) : layer = layer ?? FiloLayer.top,
       _requestKeyboardFocus = requestKeyboardFocus;

  factory LayerConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );

    final dynamicSchemas = <(String, Object)>[];
    final schemas = LayerConfigBase._getDynamicSchemaTables();

    for (final block in data.blocks) {
      final key = block.$1.value;
      if (!schemas.containsKey(key)) {
        continue;
      }
      dynamicSchemas.add((key, schemas[key]!.from(block.$2)));
    }

    return LayerConfig(
      dynamicSchemas: dynamicSchemas,
      layer: fields['layer'],
      requestKeyboardFocus: fields['requestKeyboardFocus'],
    );
  }

  @override
  String toString() {
    return '''LayerConfig(
	layer = $layer,
	_requestKeyboardFocus = $_requestKeyboardFocus,
	dynamicSchemas = ${dynamicSchemas.toString().split("\n").join("\n\t")}
)''';
  }

  @override
  bool operator ==(covariant LayerConfig other) {
    return layer == other.layer &&
        _requestKeyboardFocus == other._requestKeyboardFocus &&
        configListEqual(dynamicSchemas, other.dynamicSchemas);
  }

  @override
  int get hashCode =>
      Object.hashAll([layer, _requestKeyboardFocus, dynamicSchemas]);
}

mixin MonitorConfigI {
  /// Output name for this monitor. Defaults to `defaultMonitor`, falling back
  /// to the compositor's default output when both are unset.
  String? get _id;
  List<(String, Object)> get dynamicSchemas;
}

class MonitorConfig extends ConfigBaseI with MonitorConfigI, MonitorConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {'id': MonitorConfigBase.__id},
  );

  static BlockSchema get schema => LazySchema(
    blocksGetter: () => {
      ...staticSchema.blocks,
      ...MonitorConfigBase._getDynamicSchemaTables().map(
        (k, v) => MapEntry(k, v.schema),
      ),
    },
    fields: staticSchema.fields,
    validator: staticSchema.validator,
    ignoreNotInSchema: staticSchema.ignoreNotInSchema,
    canBeMissingSchemasGetter: () => <String>{
      ...staticSchema.canBeMissingSchemas,
      ...MonitorConfigBase._getDynamicSchemaTables().keys,
    },
  );

  @override
  final List<(String, Object)> dynamicSchemas;

  @override
  final String? _id;

  MonitorConfig({String? id, required this.dynamicSchemas}) : _id = id;

  factory MonitorConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );

    final dynamicSchemas = <(String, Object)>[];
    final schemas = MonitorConfigBase._getDynamicSchemaTables();

    for (final block in data.blocks) {
      final key = block.$1.value;
      if (!schemas.containsKey(key)) {
        continue;
      }
      dynamicSchemas.add((key, schemas[key]!.from(block.$2)));
    }

    return MonitorConfig(dynamicSchemas: dynamicSchemas, id: fields['id']);
  }

  @override
  String toString() {
    return '''MonitorConfig(
	_id = $_id,
	dynamicSchemas = ${dynamicSchemas.toString().split("\n").join("\n\t")}
)''';
  }

  @override
  bool operator ==(covariant MonitorConfig other) {
    return _id == other._id &&
        configListEqual(dynamicSchemas, other.dynamicSchemas);
  }

  @override
  int get hashCode => Object.hashAll([_id, dynamicSchemas]);
}

mixin FeathersContainerI {
  List<(String, Object)> get dynamicSchemas;
}

class FeathersContainer extends ConfigBaseI
    with FeathersContainerI, FeathersContainerBase {
  static const BlockSchema staticSchema = BlockSchema(fields: {});

  static BlockSchema get schema => LazySchema(
    blocksGetter: () => {
      ...staticSchema.blocks,
      ...FeathersContainerBase._getDynamicSchemaTables().map(
        (k, v) => MapEntry(k, v.schema),
      ),
    },
    fields: staticSchema.fields,
    validator: staticSchema.validator,
    ignoreNotInSchema: staticSchema.ignoreNotInSchema,
    canBeMissingSchemasGetter: () => <String>{
      ...staticSchema.canBeMissingSchemas,
      ...FeathersContainerBase._getDynamicSchemaTables().keys,
    },
  );

  @override
  final List<(String, Object)> dynamicSchemas;

  FeathersContainer({required this.dynamicSchemas});

  factory FeathersContainer.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );

    final dynamicSchemas = <(String, Object)>[];
    final schemas = FeathersContainerBase._getDynamicSchemaTables();

    for (final block in data.blocks) {
      final key = block.$1.value;
      if (!schemas.containsKey(key)) {
        continue;
      }
      dynamicSchemas.add((key, schemas[key]!.from(block.$2)));
    }

    return FeathersContainer(dynamicSchemas: dynamicSchemas);
  }

  @override
  String toString() {
    return '''FeathersContainer(
	dynamicSchemas = ${dynamicSchemas.toString().split("\n").join("\n\t")}
)''';
  }

  @override
  bool operator ==(covariant FeathersContainer other) {
    return configListEqual(dynamicSchemas, other.dynamicSchemas);
  }

  @override
  int get hashCode => Object.hashAll([dynamicSchemas]);
}
