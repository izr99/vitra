import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Paleta oficial de VITRA sobre vidrio ultra-transparente mate:
/// - `#101015` Obsidiana profunda (tinta oscura / superficies oscuras)
/// - `#506385` Azul pizarra acero (acento principal / estados activos)
/// - `#F1F0E1` Hueso / marfil claro (texto claro / superficies claras)
class GlassColors {
  GlassColors._();

  // ---- Colores clave de la paleta ----
  static const Color ink = Color(0xFF101015);
  static const Color slateBlue = Color(0xFF506385);
  static const Color bone = Color(0xFFF1F0E1);

  // Alias de compatibilidad en toda la app.
  static const Color electricBlue = slateBlue;
  static const Color electricBlueGlow = Color(0x66506385);

  static const Color jetBlack = ink;
  static const Color jetBlackHover = Color(0xFF1D1D26);
  static const Color pureWhite = bone;
  static const Color ivory = bone;
  static const Color ivoryHover = Color(0xFFFAF9EE);
  static const Color obsidian = ink;

  static const Color cremeBrulee = bone;
  static const Color wood = slateBlue;
  static const Color stone = ink;
  static const Color stoneSoft = Color(0xFF1E1E26);

  // ---- Modo oscuro: BLUR REAL SUAVE + ALTA TRANSPARENCIA ----
  static const Color darkBase = Color(0x22101015);
  static const Color darkPanel = Color(0x1E101015);
  static const Color darkPanelStrong = Color(0x45101015);
  static const Color darkCardActive = Color(0xEC101015);
  static const Color darkBorder = Color(0x38FFFFFF);
  static const Color darkTextPrimary = bone;
  static const Color darkTextSecondary = Color(0xCCF1F0E1);
  static const Color darkAccent = slateBlue;
  static const Color darkHover = Color(0x22FFFFFF);

  // ---- Modo claro: BLUR REAL SUAVE + ALTA TRANSPARENCIA ----
  static const Color lightBase = Color(0x2AFFFFFF);
  static const Color lightPanel = Color(0x26FFFFFF);
  static const Color lightPanelStrong = Color(0x52FFFFFF);
  static const Color lightCardActive = Color(0xF4FFFFFF);
  static const Color lightBorder = Color(0x28101015);
  static const Color lightTextPrimary = ink;
  static const Color lightTextSecondary = Color(0xCC101015);
  static const Color lightAccent = slateBlue;
  static const Color lightHover = Color(0x16101015);

  // ---- Botón primario ----
  static const Color primaryButtonBg = bone;
  static const Color primaryButtonFg = ink;

  // ---- Estados ----
  static const Color danger = Color(0xFFE05A5A);
  static const Color dangerLight = Color(0xFFC43B3B);
  static const Color successDark = Color(0xFF6B9E78);
  static const Color successLight = Color(0xFF3E724D);

  // ---- Alto contraste ----
  static const Color hcDarkBase = Color(0xF2101015);
  static const Color hcLightBase = Color(0xF5F1F0E1);
}

/// Paleta derivada del brillo actual (Claro / Oscuro).
class GlassPalette {
  const GlassPalette({
    required this.brightness,
    required this.base,
    required this.panel,
    required this.panelStrong,
    required this.cardActive,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.hover,
    required this.success,
    required this.danger,
  });

  final Brightness brightness;
  final Color base;
  final Color panel;
  final Color panelStrong;
  final Color cardActive;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color hover;
  final Color success;
  final Color danger;

  bool get isDark => brightness == Brightness.dark;

  GlassPalette withBaseOverride(Color newBase) => GlassPalette(
        brightness: brightness,
        base: newBase,
        panel: newBase,
        panelStrong: isDark ? GlassColors.hcDarkBase : GlassColors.hcLightBase,
        cardActive: isDark ? GlassColors.hcDarkBase : GlassColors.hcLightBase,
        border: isDark
            ? GlassColors.bone.withValues(alpha: 0.45)
            : GlassColors.ink.withValues(alpha: 0.25),
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        accent: accent,
        hover: hover,
        success: success,
        danger: danger,
      );

  static GlassPalette of(BuildContext context) {
    final isDark = brightnessOf(context) == Brightness.dark;
    if (MediaQuery.highContrastOf(context)) {
      return isDark
          ? dark.withBaseOverride(GlassColors.hcDarkBase)
          : light.withBaseOverride(GlassColors.hcLightBase);
    }
    return isDark ? dark : light;
  }

  static Brightness brightnessOf(BuildContext context) {
    final mode = InheritedThemeMode.of(context);
    return switch (mode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      _ => MediaQuery.platformBrightnessOf(context),
    };
  }

  static const GlassPalette dark = GlassPalette(
    brightness: Brightness.dark,
    base: GlassColors.darkBase,
    panel: GlassColors.darkPanel,
    panelStrong: GlassColors.darkPanelStrong,
    cardActive: GlassColors.darkCardActive,
    border: GlassColors.darkBorder,
    textPrimary: GlassColors.darkTextPrimary,
    textSecondary: GlassColors.darkTextSecondary,
    accent: GlassColors.darkAccent,
    hover: GlassColors.darkHover,
    success: GlassColors.successDark,
    danger: GlassColors.danger,
  );

  static const GlassPalette light = GlassPalette(
    brightness: Brightness.light,
    base: GlassColors.lightBase,
    panel: GlassColors.lightPanel,
    panelStrong: GlassColors.lightPanelStrong,
    cardActive: GlassColors.lightCardActive,
    border: GlassColors.lightBorder,
    textPrimary: GlassColors.lightTextPrimary,
    textSecondary: GlassColors.lightTextSecondary,
    accent: GlassColors.lightAccent,
    hover: GlassColors.lightHover,
    success: GlassColors.successLight,
    danger: GlassColors.dangerLight,
  );
}

class InheritedThemeMode extends InheritedWidget {
  const InheritedThemeMode({
    super.key,
    required this.themeMode,
    required super.child,
  });

  final ThemeMode themeMode;

  static ThemeMode of(BuildContext context) {
    final widget =
        context.getInheritedWidgetOfExactType<InheritedThemeMode>();
    return widget?.themeMode ?? ThemeMode.system;
  }

  @override
  bool updateShouldNotify(InheritedThemeMode oldWidget) =>
      oldWidget.themeMode != themeMode;
}

class GlassRadius {
  GlassRadius._();
  static const double window = 26;
  static const double panel = 20;
  static const double card = 16;
  static const double button = 12;
  static const double pill = 999;
  static const double input = 12;
}

class GlassSpacing {
  GlassSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

class GlassMotion {
  GlassMotion._();
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 210);
  static const Duration slow = Duration(milliseconds: 260);
  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve spring = Curves.easeOutBack;
}

List<BoxShadow> glassShadow(Brightness forBrightness) => [
      BoxShadow(
        blurRadius: 24,
        spreadRadius: -6,
        offset: const Offset(0, 10),
        color: GlassColors.ink.withValues(
          alpha: forBrightness == Brightness.dark ? 0.28 : 0.12,
        ),
      ),
    ];

/// Tipografía geométrica técnica monoespaciada (KodeMono — estilo Proto Mono).
const String appFontFamily = 'KodeMono';

ThemeData buildGlassTheme(ThemeMode mode) {
  final dark = mode != ThemeMode.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: GlassColors.slateBlue,
    brightness: dark ? Brightness.dark : Brightness.light,
  );

  final textTheme = (dark
          ? Typography.material2014().white
          : Typography.material2014().black)
      .apply(
    fontFamily: appFontFamily,
    bodyColor:
        dark ? GlassColors.darkTextPrimary : GlassColors.lightTextPrimary,
    displayColor:
        dark ? GlassColors.darkTextPrimary : GlassColors.lightTextPrimary,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    splashFactory: NoSplash.splashFactory,
    visualDensity: VisualDensity.standard,
    textTheme: textTheme,
    fontFamily: appFontFamily,
    iconTheme: IconThemeData(
      size: 18,
      color: dark ? GlassColors.darkTextPrimary : GlassColors.lightTextPrimary,
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 420),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      textStyle: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        fontFamily: appFontFamily,
        color: dark ? GlassColors.bone : GlassColors.ink,
      ),
      decoration: BoxDecoration(
        color: dark
            ? GlassColors.ink.withValues(alpha: 0.92)
            : GlassColors.bone.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: dark
              ? GlassColors.bone.withValues(alpha: 0.22)
              : GlassColors.ink.withValues(alpha: 0.14),
        ),
      ),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.hovered) ? 8.0 : 5.0),
      thumbVisibility: const WidgetStatePropertyAll(false),
      radius: const Radius.circular(999),
      thumbColor: WidgetStateProperty.resolveWith((states) {
        final base = dark ? GlassColors.bone : GlassColors.ink;
        return base.withValues(
            alpha: states.contains(WidgetState.hovered) ? 0.45 : 0.24);
      }),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: textTheme.titleLarge,
      contentTextStyle: textTheme.bodyMedium,
    ),
    sliderTheme: const SliderThemeData(
      trackHeight: 3,
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 7),
      overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(GlassColors.bone),
      trackColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? GlassColors.slateBlue
              : (dark
                  ? GlassColors.bone.withValues(alpha: 0.20)
                  : GlassColors.ink.withValues(alpha: 0.18))),
      trackOutlineColor: WidgetStatePropertyAll(
        dark
            ? GlassColors.bone.withValues(alpha: 0.22)
            : GlassColors.ink.withValues(alpha: 0.16),
      ),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
            dark ? GlassColors.darkCardActive : GlassColors.lightCardActive),
        elevation: const WidgetStatePropertyAll(0),
        padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: 6, horizontal: 4)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GlassRadius.card),
          side: BorderSide(
              color: dark ? GlassColors.darkBorder : GlassColors.lightBorder),
        )),
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: textTheme.bodyMedium,
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
            dark ? GlassColors.darkCardActive : GlassColors.lightCardActive),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GlassRadius.card),
          side: BorderSide(
              color: dark ? GlassColors.darkBorder : GlassColors.lightBorder),
        )),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: dark
          ? GlassColors.bone.withValues(alpha: 0.16)
          : GlassColors.ink.withValues(alpha: 0.12),
      thickness: 1,
      space: 1,
    ),
  );
}

const systemOverlayStyles = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
);
