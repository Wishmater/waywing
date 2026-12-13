// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'theme.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin ThemeConfigI {
  @ConfigDocDefault<ThemeMode>(ThemeMode.system)
  /// Color mode: `system`, `light`, or `dark`.
  ThemeMode get mode;

  /// Custom font family. Uses the system default when unset.
  String? get fontFamily;

  @ConfigDocDefault<double>(kDefaultFontSize)
  /// Base font size in logical pixels. Other UI sizes scale from this value.
  double get fontSize;

  /// Icon size in logical pixels. Defaults to `fontSize` when unset.
  double? get _iconSize;

  @ConfigDocDefault<List<IconType>>([
    IconType.flutter,
    IconType.direct,
    IconType.linux,
    IconType.nerdFont,
  ])
  /// Order in which icon sources are tried when rendering an icon.
  List<IconType> get iconPriority;

  @ConfigDocDefault<ConfigIconVariation>(ConfigIconVariation.normal)
  /// Flutter icon variation: `normal`, `rounded`, or `sharp`.
  ConfigIconVariation get iconFlutterVariation;

  @ConfigDocDefault<bool>(false)
  /// Use two-tone Flutter icons. Currently not implemented.
  bool get iconFlutterTwoTone;

  @ConfigDocDefault<double>(0)
  /// Flutter icon fill value between 0 and 1.
  double get iconFlutterFill;

  @ConfigDocDefault<double>(400)
  /// Flutter icon weight between 100 and 700.
  double get iconFlutterWeight;

  @ConfigDocDefault<String>("hicolor")
  String get iconLinuxTheme;

  @ConfigDocDefault<MyColor>(MyColor(0xFF2196F3))
  /// Primary seed color used to derive the Material color scheme.
  MyColor get primaryColor;

  /// Secondary color. Derived from `primaryColor` when unset.
  MyColor? get secondaryColor;

  /// Tertiary color. Derived from `primaryColor` when unset.
  MyColor? get tertiaryColor;

  /// Error color. Derived from `primaryColor` when unset.
  MyColor? get errorColor;

  /// Window background color. Accepts one color or a `[light, dark]` pair.
  AdaptativeColor? get backgroundColor;

  /// Foreground color used for text and icons.
  MyColor? get foregroundColor;

  @ConfigDocDefault<double>(1.0)
  /// Background opacity between 0 and 1.
  double get backgroundOpacity;

  @ConfigDocDefault<double>(1.0)
  /// Shadow strength multiplier for elevated surfaces.
  double get shadows;

  @ConfigDocDefault<double>(12)
  /// Corner radius for buttons.
  double get buttonRounding;

  @ConfigDocDefault<double>(24)
  /// Corner radius for containers, popovers, and other surfaces.
  double get containerRounding;

  @ConfigDocDefault<double>(2)
  /// Border width for active surfaces.
  double get activeBorderSize;

  /// Border width for inactive surfaces. Defaults to `activeBorderSize` when unset.
  double? get _inactiveBorderSize;

  @ConfigDocDefault<List<MyColor>>([MyColor(0xee33ccff), MyColor(0xee00ff99)])
  /// Gradient colors for active borders.
  List<MyColor> get activeBorderColors;

  @ConfigDocDefault<List<MyColor>>([MyColor(0xaa595959)])
  /// Gradient colors for inactive borders.
  List<MyColor> get inactiveBorderColors;

  @ConfigDocDefault<double>(45)
  /// Gradient angle in degrees for active borders.
  double get activeBorderAngle;

  @ConfigDocDefault<double>(45)
  /// Gradient angle in degrees for inactive borders.
  double get inactiveBorderAngle;
}

class ThemeConfig extends ConfigBaseI with ThemeConfigI, ThemeConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'mode': ThemeConfigBase._mode,
      'fontFamily': ThemeConfigBase._fontFamily,
      'fontSize': ThemeConfigBase._fontSize,
      'iconSize': ThemeConfigBase.__iconSize,
      'iconPriority': ThemeConfigBase._iconPriority,
      'iconFlutterVariation': ThemeConfigBase._iconFlutterVariation,
      'iconFlutterTwoTone': ThemeConfigBase._iconFlutterTwoTone,
      'iconFlutterFill': ThemeConfigBase._iconFlutterFill,
      'iconFlutterWeight': ThemeConfigBase._iconFlutterWeight,
      'iconLinuxTheme': ThemeConfigBase._iconLinuxTheme,
      'primaryColor': ThemeConfigBase._primaryColor,
      'secondaryColor': ThemeConfigBase._secondaryColor,
      'tertiaryColor': ThemeConfigBase._tertiaryColor,
      'errorColor': ThemeConfigBase._errorColor,
      'backgroundColor': ThemeConfigBase._backgroundColor,
      'foregroundColor': ThemeConfigBase._foregroundColor,
      'backgroundOpacity': ThemeConfigBase._backgroundOpacity,
      'shadows': ThemeConfigBase._shadows,
      'buttonRounding': ThemeConfigBase._buttonRounding,
      'containerRounding': ThemeConfigBase._containerRounding,
      'activeBorderSize': ThemeConfigBase._activeBorderSize,
      'inactiveBorderSize': ThemeConfigBase.__inactiveBorderSize,
      'activeBorderColors': ThemeConfigBase._activeBorderColors,
      'inactiveBorderColors': ThemeConfigBase._inactiveBorderColors,
      'activeBorderAngle': ThemeConfigBase._activeBorderAngle,
      'inactiveBorderAngle': ThemeConfigBase._inactiveBorderAngle,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final ThemeMode mode;
  @override
  final String? fontFamily;
  @override
  final double fontSize;
  @override
  final double? _iconSize;
  @override
  final List<IconType> iconPriority;
  @override
  final ConfigIconVariation iconFlutterVariation;
  @override
  final bool iconFlutterTwoTone;
  @override
  final double iconFlutterFill;
  @override
  final double iconFlutterWeight;
  @override
  final String iconLinuxTheme;
  @override
  final MyColor primaryColor;
  @override
  final MyColor? secondaryColor;
  @override
  final MyColor? tertiaryColor;
  @override
  final MyColor? errorColor;
  @override
  final AdaptativeColor? backgroundColor;
  @override
  final MyColor? foregroundColor;
  @override
  final double backgroundOpacity;
  @override
  final double shadows;
  @override
  final double buttonRounding;
  @override
  final double containerRounding;
  @override
  final double activeBorderSize;
  @override
  final double? _inactiveBorderSize;
  @override
  final List<MyColor> activeBorderColors;
  @override
  final List<MyColor> inactiveBorderColors;
  @override
  final double activeBorderAngle;
  @override
  final double inactiveBorderAngle;

  ThemeConfig({
    ThemeMode? mode,
    this.fontFamily,
    double? fontSize,
    double? iconSize,
    List<IconType>? iconPriority,
    ConfigIconVariation? iconFlutterVariation,
    bool? iconFlutterTwoTone,
    double? iconFlutterFill,
    double? iconFlutterWeight,
    String? iconLinuxTheme,
    MyColor? primaryColor,
    this.secondaryColor,
    this.tertiaryColor,
    this.errorColor,
    this.backgroundColor,
    this.foregroundColor,
    double? backgroundOpacity,
    double? shadows,
    double? buttonRounding,
    double? containerRounding,
    double? activeBorderSize,
    double? inactiveBorderSize,
    List<MyColor>? activeBorderColors,
    List<MyColor>? inactiveBorderColors,
    double? activeBorderAngle,
    double? inactiveBorderAngle,
  }) : mode = mode ?? ThemeMode.system,
       fontSize = fontSize ?? kDefaultFontSize,
       _iconSize = iconSize,
       iconPriority =
           iconPriority ??
           [
             IconType.flutter,
             IconType.direct,
             IconType.linux,
             IconType.nerdFont,
           ],
       iconFlutterVariation =
           iconFlutterVariation ?? ConfigIconVariation.normal,
       iconFlutterTwoTone = iconFlutterTwoTone ?? false,
       iconFlutterFill = iconFlutterFill ?? 0,
       iconFlutterWeight = iconFlutterWeight ?? 400,
       iconLinuxTheme = iconLinuxTheme ?? "hicolor",
       primaryColor = primaryColor ?? MyColor(0xFF2196F3),
       backgroundOpacity = backgroundOpacity ?? 1.0,
       shadows = shadows ?? 1.0,
       buttonRounding = buttonRounding ?? 12,
       containerRounding = containerRounding ?? 24,
       activeBorderSize = activeBorderSize ?? 2,
       _inactiveBorderSize = inactiveBorderSize,
       activeBorderColors =
           activeBorderColors ?? [MyColor(0xee33ccff), MyColor(0xee00ff99)],
       inactiveBorderColors = inactiveBorderColors ?? [MyColor(0xaa595959)],
       activeBorderAngle = activeBorderAngle ?? 45,
       inactiveBorderAngle = inactiveBorderAngle ?? 45;

  factory ThemeConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return ThemeConfig(
      mode: fields['mode'],
      fontFamily: fields['fontFamily'],
      fontSize: fields['fontSize'],
      iconSize: fields['iconSize'],
      iconPriority: fields['iconPriority'],
      iconFlutterVariation: fields['iconFlutterVariation'],
      iconFlutterTwoTone: fields['iconFlutterTwoTone'],
      iconFlutterFill: fields['iconFlutterFill'],
      iconFlutterWeight: fields['iconFlutterWeight'],
      iconLinuxTheme: fields['iconLinuxTheme'],
      primaryColor: fields['primaryColor'],
      secondaryColor: fields['secondaryColor'],
      tertiaryColor: fields['tertiaryColor'],
      errorColor: fields['errorColor'],
      backgroundColor: fields['backgroundColor'],
      foregroundColor: fields['foregroundColor'],
      backgroundOpacity: fields['backgroundOpacity'],
      shadows: fields['shadows'],
      buttonRounding: fields['buttonRounding'],
      containerRounding: fields['containerRounding'],
      activeBorderSize: fields['activeBorderSize'],
      inactiveBorderSize: fields['inactiveBorderSize'],
      activeBorderColors: fields['activeBorderColors'],
      inactiveBorderColors: fields['inactiveBorderColors'],
      activeBorderAngle: fields['activeBorderAngle'],
      inactiveBorderAngle: fields['inactiveBorderAngle'],
    );
  }

  @override
  String toString() {
    return '''ThemeConfig(
	mode = $mode,
	fontFamily = $fontFamily,
	fontSize = $fontSize,
	_iconSize = $_iconSize,
	iconPriority = $iconPriority,
	iconFlutterVariation = $iconFlutterVariation,
	iconFlutterTwoTone = $iconFlutterTwoTone,
	iconFlutterFill = $iconFlutterFill,
	iconFlutterWeight = $iconFlutterWeight,
	iconLinuxTheme = $iconLinuxTheme,
	primaryColor = $primaryColor,
	secondaryColor = $secondaryColor,
	tertiaryColor = $tertiaryColor,
	errorColor = $errorColor,
	backgroundColor = $backgroundColor,
	foregroundColor = $foregroundColor,
	backgroundOpacity = $backgroundOpacity,
	shadows = $shadows,
	buttonRounding = $buttonRounding,
	containerRounding = $containerRounding,
	activeBorderSize = $activeBorderSize,
	_inactiveBorderSize = $_inactiveBorderSize,
	activeBorderColors = $activeBorderColors,
	inactiveBorderColors = $inactiveBorderColors,
	activeBorderAngle = $activeBorderAngle,
	inactiveBorderAngle = $inactiveBorderAngle
)''';
  }

  @override
  bool operator ==(covariant ThemeConfig other) {
    return mode == other.mode &&
        fontFamily == other.fontFamily &&
        fontSize == other.fontSize &&
        _iconSize == other._iconSize &&
        iconPriority == other.iconPriority &&
        iconFlutterVariation == other.iconFlutterVariation &&
        iconFlutterTwoTone == other.iconFlutterTwoTone &&
        iconFlutterFill == other.iconFlutterFill &&
        iconFlutterWeight == other.iconFlutterWeight &&
        iconLinuxTheme == other.iconLinuxTheme &&
        primaryColor == other.primaryColor &&
        secondaryColor == other.secondaryColor &&
        tertiaryColor == other.tertiaryColor &&
        errorColor == other.errorColor &&
        backgroundColor == other.backgroundColor &&
        foregroundColor == other.foregroundColor &&
        backgroundOpacity == other.backgroundOpacity &&
        shadows == other.shadows &&
        buttonRounding == other.buttonRounding &&
        containerRounding == other.containerRounding &&
        activeBorderSize == other.activeBorderSize &&
        _inactiveBorderSize == other._inactiveBorderSize &&
        activeBorderColors == other.activeBorderColors &&
        inactiveBorderColors == other.inactiveBorderColors &&
        activeBorderAngle == other.activeBorderAngle &&
        inactiveBorderAngle == other.inactiveBorderAngle;
  }

  @override
  int get hashCode => Object.hashAll([
    mode,
    fontFamily,
    fontSize,
    _iconSize,
    iconPriority,
    iconFlutterVariation,
    iconFlutterTwoTone,
    iconFlutterFill,
    iconFlutterWeight,
    iconLinuxTheme,
    primaryColor,
    secondaryColor,
    tertiaryColor,
    errorColor,
    backgroundColor,
    foregroundColor,
    backgroundOpacity,
    shadows,
    buttonRounding,
    containerRounding,
    activeBorderSize,
    _inactiveBorderSize,
    activeBorderColors,
    inactiveBorderColors,
    activeBorderAngle,
    inactiveBorderAngle,
  ]);
}
