import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lgw;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app_theme.dart';

export 'app_theme.dart'
    show
        GlassPalette,
        GlassColors,
        GlassRadius,
        GlassSpacing,
        GlassMotion,
        InheritedThemeMode,
        glassShadow,
        buildGlassTheme;

/// Superficie **Liquid Glass real** (powered by `liquid_glass_widgets` GPU
/// fragment shader): refracción óptica de lente curva, dispersión cromática en
/// bordes, reflejos especulares Fresnel y esquinas superelipse Apple iOS 26/27.
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.radius = GlassRadius.panel,
    this.padding,
    this.sigma = 6,
    this.floating = false,
    this.color,
    this.specular = true,
    this.borderAlpha,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double sigma;
  final bool floating;
  final Color? color;
  final bool specular;
  final double? borderAlpha;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final dark = p.isDark;
    final highContrast = MediaQuery.highContrastOf(context);

    final innerChild =
        padding != null ? Padding(padding: padding!, child: child) : child;

    if (highContrast) {
      return Container(
        decoration: BoxDecoration(
          color: color ?? p.panel,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: p.border, width: 1.2),
          boxShadow: floating ? glassShadow(p.brightness) : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: innerChild,
        ),
      );
    }

    final glassTint = color ??
        (dark
            ? const Color.fromRGBO(255, 255, 255, 0.08)
            : const Color.fromRGBO(255, 255, 255, 0.20));

    final settings = lgw.LiquidGlassSettings(
      glassColor: glassTint,
      thickness: 12,
      blur: sigma.clamp(2.0, 14.0).toDouble(),
      refractiveIndex: 1.35,
      chromaticAberration: 0.04,
      lightIntensity: dark ? 0.68 : 0.76,
      ambientStrength: dark ? 0.08 : 0.14,
      fresnelStrength: 1.0,
      rimLight: dark ? 0.42 : 0.72,
      saturation: 1.30,
      specularSharpness: lgw.GlassSpecularSharpness.medium,
      // Mantener shadow vacía aquí: AdaptiveGlass._wrapWithLightModeShadow
      // envuelve el árbol en un Stack solo en modo claro cuando hay sombra, lo
      // que desmontaría hijos con estado (como PdfViewer) al alternar tema.
      // La sombra flotante se pinta fuera con DecoratedBox constante.
      shadow: const [],
    );

    final outerShadows = floating
        ? [
            BoxShadow(
              blurRadius: 20,
              spreadRadius: 0,
              offset: const Offset(0, 6),
              blurStyle: BlurStyle.outer,
              color: GlassColors.ink.withValues(alpha: dark ? 0.24 : 0.10),
            ),
          ]
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        double effectiveRadius = radius;
        final maxW = constraints.hasBoundedWidth ? constraints.maxWidth : 1000.0;
        final maxH =
            constraints.hasBoundedHeight ? constraints.maxHeight : 1000.0;
        final halfMin = math.min(maxW, maxH) / 2;
        if (effectiveRadius > halfMin && halfMin > 0) {
          effectiveRadius = halfMin;
        }
        if (effectiveRadius > 48) {
          effectiveRadius = 28;
        }

        // GlassQuality.standard usa LightweightLiquidGlass (shader GPU 2D
        // calibrado con bisel especular Fresnel + blur en vivo), 100% visible
        // sobre ventanas Acrylic transparentes de Windows.
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(effectiveRadius),
            boxShadow: outerShadows,
          ),
          child: lgw.AdaptiveGlass(
            shape: lgw.LiquidRoundedSuperellipse(borderRadius: effectiveRadius),
            quality: lgw.GlassQuality.standard,
            settings: settings,
            allowElevation: false,
            child: innerChild,
          ),
        );
      },
    );
  }
}

/// Marca limpia `VITRA` sin símbolos decorativos innecesarios.
class VitraBrandMark extends StatelessWidget {
  const VitraBrandMark({
    super.key,
    this.fontSize = 15,
  });

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    return Text(
      'VITRA',
      textHeightBehavior: const TextHeightBehavior(
        applyHeightToFirstAscent: false,
        applyHeightToLastDescent: false,
      ),
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        letterSpacing: 3.0,
        height: 1.15,
        color: p.textPrimary,
        fontFamily: 'KodeMono',
      ),
    );
  }
}

/// Botón circular de vidrio mate para el dock lateral, con estado activo azul
/// cobalto brillante.
class CircularGlassButton extends StatefulWidget {
  const CircularGlassButton({
    super.key,
    required this.icon,
    this.tooltip,
    this.onPressed,
    this.active = false,
    this.size = 42,
    this.iconSize = 18,
  });

  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;
  final bool active;
  final double size;
  final double iconSize;

  @override
  State<CircularGlassButton> createState() => _CircularGlassButtonState();
}

class _CircularGlassButtonState extends State<CircularGlassButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final dark = p.isDark;
    final enabled = widget.onPressed != null;

    final bg = widget.active
        ? GlassColors.slateBlue
        : dark
            ? (_hover && enabled
                ? Colors.white.withValues(alpha: 0.16)
                : Colors.white.withValues(alpha: 0.07))
            : (_hover && enabled
                ? GlassColors.ink.withValues(alpha: 0.10)
                : Colors.white.withValues(alpha: 0.28));

    final border = widget.active
        ? GlassColors.bone.withValues(alpha: 0.40)
        : dark
            ? Colors.white.withValues(alpha: _hover ? 0.42 : 0.22)
            : GlassColors.ink.withValues(alpha: _hover ? 0.24 : 0.14);

    final fg = widget.active
        ? GlassColors.bone
        : !enabled
            ? p.textSecondary.withValues(alpha: 0.35)
            : p.textPrimary;

    final button = MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? widget.onPressed : null,
        child: AnimatedContainer(
          duration: GlassMotion.fast,
          curve: GlassMotion.emphasized,
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bg,
            border: Border.all(color: border, width: 1.0),
            boxShadow: widget.active
                ? const [
                    BoxShadow(
                      blurRadius: 16,
                      spreadRadius: 0,
                      color: GlassColors.electricBlueGlow,
                    ),
                  ]
                : null,
          ),
          child: Icon(widget.icon, size: widget.iconSize, color: fg),
        ),
      ),
    );

    if (widget.tooltip == null || widget.tooltip!.isEmpty) return button;
    return Tooltip(message: widget.tooltip!, child: button);
  }
}

/// Botón circular sólido de contraste (negro en modo claro / oscuro para el
/// pie del dock lateral y controles discretos).
class JetCircleButton extends StatefulWidget {
  const JetCircleButton({
    super.key,
    required this.icon,
    this.tooltip,
    this.onPressed,
    this.size = 42,
    this.iconSize = 18,
    this.active = false,
  });

  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final bool active;

  @override
  State<JetCircleButton> createState() => _JetCircleButtonState();
}

class _JetCircleButtonState extends State<JetCircleButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final button = MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: enabled ? widget.onPressed : null,
        child: AnimatedContainer(
          duration: GlassMotion.fast,
          curve: GlassMotion.emphasized,
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.active
                ? GlassColors.electricBlue
                : (_hover && enabled
                    ? GlassColors.jetBlackHover
                    : GlassColors.jetBlack),
            border: Border.all(
              color: Colors.white.withValues(alpha: _hover ? 0.28 : 0.14),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                blurRadius: widget.active ? 16 : 10,
                offset: const Offset(0, 4),
                color: widget.active
                    ? GlassColors.electricBlueGlow
                    : Colors.black.withValues(alpha: 0.30),
              ),
            ],
          ),
          child: Icon(
            widget.icon,
            size: widget.iconSize,
            color: enabled ? Colors.white : Colors.white.withValues(alpha: 0.35),
          ),
        ),
      ),
    );

    if (widget.tooltip == null || widget.tooltip!.isEmpty) return button;
    return Tooltip(message: widget.tooltip!, child: button);
  }
}

/// Panel/tarjeta de vidrio.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.radius = GlassRadius.panel,
    this.padding,
    this.color,
    this.borderColor,
    this.floating = false,
    this.liquid = true,
    this.sigma = 22,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final bool floating;
  final bool liquid;
  final double sigma;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    if (liquid) {
      return LiquidGlass(
        radius: radius,
        padding: padding,
        floating: floating,
        sigma: sigma,
        color: color ?? p.panel,
        child: child,
      );
    }
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.panel,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? p.border, width: 1),
        boxShadow: floating ? glassShadow(p.brightness) : null,
      ),
      child: child,
    );
  }
}

/// Botón de icono minimalista con hover y foco visible.
class GlassIconButton extends StatefulWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    this.tooltip,
    this.onPressed,
    this.size = 18,
    this.boxSize = 32,
    this.color,
    this.active = false,
    this.danger = false,
  });

  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;
  final double size;
  final double boxSize;
  final Color? color;
  final bool active;
  final bool danger;

  @override
  State<GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<GlassIconButton> {
  bool _hover = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final enabled = widget.onPressed != null;
    final fg = widget.danger
        ? p.danger
        : widget.color ?? (widget.active ? Colors.white : p.textPrimary);
    final bg = !enabled
        ? Colors.transparent
        : widget.active
            ? GlassColors.electricBlue
            : (_hover ? p.hover : Colors.transparent);
    final label = widget.tooltip ?? '';
    return Semantics(
      button: true,
      enabled: enabled,
      label: label.isEmpty ? null : label,
      child: Tooltip(
        message: label,
        child: MouseRegion(
          cursor:
              enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: FocusableActionDetector(
            enabled: enabled,
            mouseCursor: MouseCursor.defer,
            onFocusChange: (v) => setState(() => _focused = v),
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) {
                  widget.onPressed?.call();
                  return null;
                },
              ),
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: enabled ? widget.onPressed : null,
              child: AnimatedContainer(
                duration: GlassMotion.fast,
                curve: GlassMotion.emphasized,
                width: widget.boxSize,
                height: widget.boxSize,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(GlassRadius.pill),
                  border: _focused
                      ? Border.all(color: p.accent, width: 1.5)
                      : null,
                ),
                child: Icon(
                  widget.icon,
                  size: widget.size,
                  color: enabled
                      ? fg
                      : p.textSecondary.withValues(alpha: 0.40),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón primario píldora: blanco nítido en oscuro, negro nítido en claro.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _hover = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final dark = p.isDark;
    final enabled = widget.onPressed != null;
    final bg = dark
        ? (_hover ? GlassColors.ivoryHover : GlassColors.bone)
        : (_hover ? GlassColors.jetBlackHover : GlassColors.ink);
    final fg = dark ? GlassColors.ink : GlassColors.bone;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: MouseRegion(
        cursor:
            enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: FocusableActionDetector(
          enabled: enabled,
          onFocusChange: (v) => setState(() => _focused = v),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onPressed?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            child: AnimatedOpacity(
              duration: GlassMotion.fast,
              opacity: enabled ? 1 : 0.45,
              child: AnimatedContainer(
                duration: GlassMotion.fast,
                curve: GlassMotion.emphasized,
                height: widget.compact ? 30 : 36,
                padding: EdgeInsets.symmetric(
                    horizontal: widget.compact ? 12 : 18),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(GlassRadius.pill),
                  border: _focused
                      ? Border.all(color: p.accent, width: 1.5)
                      : null,
                  boxShadow: enabled
                      ? [
                          BoxShadow(
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                            color: Colors.black.withValues(alpha: 0.18),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, size: 14, color: fg),
                      const SizedBox(width: 7),
                    ],
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: fg,
                        fontFamily: 'KodeMono',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón secundario translúcido tipo píldora.
class GhostButton extends StatefulWidget {
  const GhostButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.danger = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool danger;

  @override
  State<GhostButton> createState() => _GhostButtonState();
}

class _GhostButtonState extends State<GhostButton> {
  bool _hover = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final dark = p.isDark;
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: MouseRegion(
        cursor:
            enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: FocusableActionDetector(
          enabled: enabled,
          onFocusChange: (v) => setState(() => _focused = v),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onPressed?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            child: AnimatedOpacity(
              duration: GlassMotion.fast,
              opacity: enabled ? 1.0 : 0.42,
              child: AnimatedContainer(
                duration: GlassMotion.fast,
                curve: GlassMotion.emphasized,
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: _hover && enabled
                      ? p.hover
                      : (dark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.black.withValues(alpha: 0.05)),
                  borderRadius: BorderRadius.circular(GlassRadius.pill),
                  border: Border.all(
                    color: _focused
                        ? p.accent
                        : (dark
                            ? Colors.white.withValues(alpha: 0.22)
                            : Colors.black.withValues(alpha: 0.14)),
                    width: _focused ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon,
                          size: 14,
                          color: widget.danger ? p.danger : p.textPrimary),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'KodeMono',
                        color: widget.danger ? p.danger : p.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Control segmentado tipo píldora neutra.
class GlassSegmented<T> extends StatelessWidget {
  const GlassSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<(T, IconData, String)> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final dark = p.isDark;
    final disabled = MediaQuery.disableAnimationsOf(context);
    return Container(
      height: 30,
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: dark
            ? Colors.black.withValues(alpha: 0.26)
            : Colors.black.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(GlassRadius.pill),
        border: Border.all(
          color: dark
              ? Colors.white.withValues(alpha: 0.16)
              : Colors.black.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (value, icon, label) in segments)
            _Segment(
              icon: icon,
              label: label,
              selected: value == selected,
              palette: p,
              disabled: disabled,
              onTap: () => onChanged(value),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatefulWidget {
  const _Segment({
    required this.icon,
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
    this.disabled = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final GlassPalette palette;
  final VoidCallback onTap;
  final bool disabled;

  @override
  State<_Segment> createState() => _SegmentState();
}

class _SegmentState extends State<_Segment> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final dark = p.isDark;
    return Tooltip(
      message: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: widget.disabled ? Duration.zero : GlassMotion.normal,
            curve: GlassMotion.emphasized,
            height: 25,
            padding: const EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(
              color: widget.selected
                  ? (dark ? GlassColors.bone : GlassColors.ink)
                  : (_hover ? p.hover : Colors.transparent),
              borderRadius: BorderRadius.circular(GlassRadius.pill),
            ),
            child: Icon(
              widget.icon,
              size: 14,
              color: widget.selected
                  ? (dark ? GlassColors.ink : GlassColors.bone)
                  : (_hover ? p.textPrimary : p.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Campo de entrada translúcido neutro.
class GlassTextField extends StatelessWidget {
  const GlassTextField({
    super.key,
    this.controller,
    this.hint,
    this.onSubmitted,
    this.onChanged,
    this.prefixIcon,
    this.suffix,
    this.autofocus = false,
    this.focusNode,
    this.dense = false,
  });

  final TextEditingController? controller;
  final String? hint;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool autofocus;
  final FocusNode? focusNode;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final dark = p.isDark;
    return Container(
      height: dense ? 30 : 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: dark
            ? Colors.black.withValues(alpha: 0.28)
            : Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(GlassRadius.pill),
        border: Border.all(
          color: dark
              ? Colors.white.withValues(alpha: 0.20)
              : Colors.black.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        children: [
          if (prefixIcon != null) ...[
            Icon(prefixIcon, size: 14, color: p.textSecondary),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: autofocus,
              onSubmitted: onSubmitted,
              onChanged: onChanged,
              style: TextStyle(
                fontSize: 13,
                color: p.textPrimary,
                fontFamily: 'KodeMono',
              ),
              cursorColor: p.accent,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: p.textSecondary,
                  fontFamily: 'KodeMono',
                ),
              ),
            ),
          ),
          ?suffix,
        ],
      ),
    );
  }
}

/// Menú contextual de vidrio neutro.
class GlassContextMenu {
  GlassContextMenu._();

  static Future<void> show({
    required BuildContext context,
    required Offset position,
    required List<(IconData, String, VoidCallback)> actions,
  }) async {
    final overlay = Overlay.of(context, rootOverlay: true)
        .context
        .findRenderObject() as RenderBox;
    final p = GlassPalette.of(context);
    await showMenu<void>(
      context: context,
      position: RelativeRect.fromRect(
        position & const Size(1, 1),
        Offset.zero & overlay.size,
      ),
      color: p.cardActive,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GlassRadius.card),
        side: BorderSide(color: p.border),
      ),
      shadowColor: Colors.black54,
      elevation: 20,
      items: [
        for (final (icon, label, onTap) in actions)
          PopupMenuItem<void>(
            height: 36,
            onTap: onTap,
            child: Row(
              children: [
                Icon(icon, size: 15, color: p.textPrimary),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: p.textPrimary,
                    fontFamily: 'KodeMono',
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class ThinIcon extends StatelessWidget {
  const ThinIcon(this.icon, {super.key, this.size = 18, this.color});

  final IconData icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    return Icon(icon, size: size, color: color ?? p.textPrimary);
  }
}

class AppIcons {
  AppIcons._();
  static const IconData home = LucideIcons.house;
  static const IconData thumbnails = LucideIcons.layoutGrid;
  static const IconData outline = LucideIcons.list;
  static const IconData markup = LucideIcons.highlighter;
  static const IconData settings = LucideIcons.settings;
  static const IconData panelCollapse = LucideIcons.panelLeftClose;
  static const IconData panelExpand = LucideIcons.panelLeftOpen;
  static const IconData search = LucideIcons.search;
  static const IconData open = LucideIcons.folderOpen;
  static const IconData save = LucideIcons.save;
  static const IconData print = LucideIcons.printer;
  static const IconData zoomIn = LucideIcons.plus;
  static const IconData zoomOut = LucideIcons.minus;
  static const IconData fitWidth = LucideIcons.moveHorizontal;
  static const IconData fitPage = LucideIcons.maximize;
  static const IconData viewContinuous = LucideIcons.galleryVertical;
  static const IconData viewSingle = LucideIcons.rectangleVertical;
  static const IconData viewTwo = LucideIcons.columns2;
  static const IconData nightMode = LucideIcons.moonStar;
  static const IconData themeSystem = LucideIcons.monitor;
  static const IconData themeLight = LucideIcons.sun;
  static const IconData themeDark = LucideIcons.moon;
  static const IconData presentation = LucideIcons.presentation;
  static const IconData highlighter = LucideIcons.highlighter;
  static const IconData underline = LucideIcons.underline;
  static const IconData strike = LucideIcons.strikethrough;
  static const IconData eraser = LucideIcons.eraser;
  static const IconData freeText = LucideIcons.type;
  static const IconData ink = LucideIcons.pen;
  static const IconData note = LucideIcons.stickyNote;
  static const IconData signature = LucideIcons.signature;
  static const IconData undo = LucideIcons.undo2;
  static const IconData redo = LucideIcons.redo2;
  static const IconData close = LucideIcons.x;
  static const IconData minimize = LucideIcons.minus;
  static const IconData maximize = LucideIcons.square;
  static const IconData restore = LucideIcons.copy;
  static const IconData rotateCw = LucideIcons.rotateCw;
  static const IconData rotateCcw = LucideIcons.rotateCcw;
  static const IconData trash = LucideIcons.trash2;
  static const IconData chevronRight = LucideIcons.chevronRight;
  static const IconData chevronDown = LucideIcons.chevronDown;
  static const IconData chevronLeft = LucideIcons.chevronLeft;
  static const IconData file = LucideIcons.fileText;
  static const IconData clock = LucideIcons.clock;
  static const IconData alert = LucideIcons.triangleAlert;
  static const IconData info = LucideIcons.info;
  static const IconData check = LucideIcons.check;
  static const IconData download = LucideIcons.download;
  static const IconData forms = LucideIcons.textCursorInput;
  static const IconData goToPage = LucideIcons.hash;
  static const IconData copy = LucideIcons.copy;
  static const IconData selectAll = LucideIcons.textSelect;
}
