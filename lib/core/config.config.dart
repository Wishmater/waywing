// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'config.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin MainConfigI {
  @ConfigDocDefault<int>(0)
  /// Index of the output where the layer surfaces are created.
  int get monitor;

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
  /// Whether layer surfaces may request keyboard focus from the compositor.
  bool get requestKeyboardFocus;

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
      'monitor': MainConfigBase._monitor,
      'socketPath': MainConfigBase._socketPath,
      'focusGrab': MainConfigBase._focusGrab,
      'focusContainerOnMouseOver': MainConfigBase._focusContainerOnMouseOver,
      'enableAnimations': MainConfigBase._enableAnimations,
      'animationSpeed': MainConfigBase._animationSpeed,
      'animationDamping': MainConfigBase._animationDamping,
      'animationFitting': MainConfigBase._animationFitting,
      'animationSwitching': MainConfigBase._animationSwitching,
      'requestKeyboardFocus': MainConfigBase._requestKeyboardFocus,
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
  final int monitor;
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
  final bool requestKeyboardFocus;
  @override
  final bool internalDebugIcons;

  @override
  final LoggingConfig logging;
  @override
  final ThemeConfig theme;

  MainConfig({
    int? monitor,
    this.socketPath,
    bool? focusGrab,
    bool? focusContainerOnMouseOver,
    bool? enableAnimations,
    double? animationSpeed,
    double? animationDamping,
    AnimationFitting? animationFitting,
    AnimationSwitching? animationSwitching,
    bool? requestKeyboardFocus,
    bool? internalDebugIcons,
    required this.logging,
    required this.theme,
    required this.dynamicSchemas,
  }) : monitor = monitor ?? 0,
       focusGrab = focusGrab ?? kReleaseMode,
       focusContainerOnMouseOver = focusContainerOnMouseOver ?? true,
       enableAnimations = enableAnimations ?? true,
       animationSpeed = animationSpeed ?? 1,
       animationDamping = animationDamping ?? 1,
       animationFitting = animationFitting ?? AnimationFitting.clip,
       animationSwitching =
           animationSwitching ?? AnimationSwitching.fadeThrough,
       requestKeyboardFocus = requestKeyboardFocus ?? false,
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
      monitor: fields['monitor'],
      socketPath: fields['socketPath'],
      focusGrab: fields['focusGrab'],
      focusContainerOnMouseOver: fields['focusContainerOnMouseOver'],
      enableAnimations: fields['enableAnimations'],
      animationSpeed: fields['animationSpeed'],
      animationDamping: fields['animationDamping'],
      animationFitting: fields['animationFitting'],
      animationSwitching: fields['animationSwitching'],
      requestKeyboardFocus: fields['requestKeyboardFocus'],
      internalDebugIcons: fields['internalDebugIcons'],
      logging: LoggingConfig.fromBlock(data.firstBlockWith('Logging')!),
      theme: ThemeConfig.fromBlock(data.firstBlockWith('Theme')!),
    );
  }

  @override
  String toString() {
    return '''MainConfig(
	monitor = $monitor,
	socketPath = $socketPath,
	focusGrab = $focusGrab,
	focusContainerOnMouseOver = $focusContainerOnMouseOver,
	enableAnimations = $enableAnimations,
	animationSpeed = $animationSpeed,
	animationDamping = $animationDamping,
	animationFitting = $animationFitting,
	animationSwitching = $animationSwitching,
	requestKeyboardFocus = $requestKeyboardFocus,
	internalDebugIcons = $internalDebugIcons,
	logging = ${logging.toString().split("\n").join("\n\t")},
	theme = ${theme.toString().split("\n").join("\n\t")},
	dynamicSchemas = ${dynamicSchemas.toString().split("\n").join("\n\t")}
)''';
  }

  @override
  bool operator ==(covariant MainConfig other) {
    return monitor == other.monitor &&
        socketPath == other.socketPath &&
        focusGrab == other.focusGrab &&
        focusContainerOnMouseOver == other.focusContainerOnMouseOver &&
        enableAnimations == other.enableAnimations &&
        animationSpeed == other.animationSpeed &&
        animationDamping == other.animationDamping &&
        animationFitting == other.animationFitting &&
        animationSwitching == other.animationSwitching &&
        requestKeyboardFocus == other.requestKeyboardFocus &&
        internalDebugIcons == other.internalDebugIcons &&
        logging == other.logging &&
        theme == other.theme &&
        configListEqual(dynamicSchemas, other.dynamicSchemas);
  }

  @override
  int get hashCode => Object.hashAll([
    monitor,
    socketPath,
    focusGrab,
    focusContainerOnMouseOver,
    enableAnimations,
    animationSpeed,
    animationDamping,
    animationFitting,
    animationSwitching,
    requestKeyboardFocus,
    internalDebugIcons,
    logging,
    theme,
    dynamicSchemas,
  ]);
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
