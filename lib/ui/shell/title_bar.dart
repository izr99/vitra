import 'package:flutter/material.dart';
import 'package:window_manager/legacy.dart' as wm;

import '../../app.dart';
import '../../core/glass.dart';
import '../../engine/print_service.dart';
import '../../engine/save_service.dart';
import '../../l10n/app_localizations.dart';
import '../../platform/window_service.dart';
import '../../state/app_state.dart';
import '../../state/tabs_state.dart';
import '../home/home_view.dart';
import '../viewer/view_mode_pill.dart';
import 'tabs_bar.dart';

/// Barra superior flotante tipo cápsula con zona de arrastre completa en el
/// fondo y espacio libre garantizado en el centro para mover la ventana siempre.
class TitleBar extends StatelessWidget {
  const TitleBar({
    super.key,
    required this.appState,
    required this.tabsState,
    required this.isMaximized,
    required this.onToggleMaximize,
  });

  final AppState appState;
  final TabsState tabsState;
  final bool isMaximized;
  final VoidCallback onToggleMaximize;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final macPadding = isMacOSPlatform ? 74.0 : 20.0;

    return LiquidGlass(
      radius: 25,
      sigma: 6,
      floating: true,
      child: SizedBox(
        height: 50,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Capa base: CUALQUIER espacio vacío de la barra arrastra la ventana
            // (y doble clic maximiza/restaura).
            Positioned.fill(
              child: _DragBackground(
                onToggleMaximize: onToggleMaximize,
                child: const SizedBox.expand(),
              ),
            ),

            // Contenido interactivo centrado verticalmente al píxel.
            Positioned.fill(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(width: macPadding),
                  // Marca arrastrable centrada.
                  const IgnorePointer(
                    child: Center(
                      child: VitraBrandMark(fontSize: 15),
                    ),
                  ),
                  const SizedBox(width: 14),

                // Pestañas (acotadas para no invadir la zona de arrastre).
                Expanded(
                  child: AnimatedBuilder(
                    animation: tabsState,
                    builder: (context, _) {
                      if (!tabsState.hasTabs) {
                        return const SizedBox.expand();
                      }
                      return Row(
                        children: [
                          Flexible(
                            fit: FlexFit.loose,
                            child: TabsBar(tabsState: tabsState),
                          ),
                          const SizedBox(width: 2),
                          GlassIconButton(
                            icon: AppIcons.zoomIn,
                            tooltip: l10n.homeBrowseFiles,
                            size: 14,
                            boxSize: 26,
                            onPressed: () =>
                                HomeView.openFileDialog(context, tabsState),
                          ),
                          // Espacio mínimo GARANTIZADO para agarrar y mover la ventana.
                          const SizedBox(width: 68),
                        ],
                      );
                    },
                  ),
                ),

                // Controles compactos del visor (solo con PDF abierto).
                AnimatedBuilder(
                  animation: Listenable.merge([
                    tabsState,
                    appState,
                    if (tabsState.active != null) tabsState.active!,
                    if (tabsState.active != null) tabsState.active!.editor,
                  ]),
                  builder: (context, _) {
                    final tab = tabsState.active;
                    if (tab == null) return const SizedBox.shrink();
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ViewModePill(tabsState: tabsState),
                        const SizedBox(width: 6),
                        _ZoomCluster(tab: tab, palette: p, l10n: l10n),
                        const SizedBox(width: 4),
                        GlassIconButton(
                          icon: AppIcons.search,
                          tooltip: l10n.searchHint,
                          size: 14,
                          boxSize: 28,
                          active: tab.searchVisible,
                          onPressed: tab.toggleSearch,
                        ),
                        GlassIconButton(
                          icon: AppIcons.nightMode,
                          tooltip: l10n.nightMode,
                          size: 14,
                          boxSize: 28,
                          active: appState.nightReading,
                          onPressed: () =>
                              appState.setNightReading(!appState.nightReading),
                        ),
                        GlassIconButton(
                          icon: AppIcons.print,
                          tooltip: l10n.printDocument,
                          size: 14,
                          boxSize: 28,
                          onPressed: () async {
                            try {
                              await PrintService.printDocument(tab);
                            } catch (_) {}
                          },
                        ),
                        GlassIconButton(
                          icon: AppIcons.presentation,
                          tooltip: l10n.presentationEnter,
                          size: 14,
                          boxSize: 28,
                          onPressed: () => _togglePresentation(tabsState),
                        ),
                        if (tab.dirty) ...[
                          const SizedBox(width: 4),
                          PrimaryButton(
                            label: l10n.commonSave,
                            icon: AppIcons.save,
                            compact: true,
                            onPressed: () async {
                              if (tab.editor.saving) return;
                              try {
                                await SaveService.save(tab, l10n);
                              } catch (_) {}
                            },
                          ),
                        ],
                        const SizedBox(width: 8),
                      ],
                    );
                  },
                ),

                if (isWindowsPlatform) ...[
                  _WindowButtons(
                    isMaximized: isMaximized,
                    onToggleMaximize: onToggleMaximize,
                    palette: p,
                  ),
                  const SizedBox(width: 10),
                ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _togglePresentation(TabsState tabsState) async {
  if (!tabsState.hasTabs) return;
  final entering = !tabsState.presentationMode;
  tabsState.setPresentationMode(entering);
  await WindowService.setFullScreen(entering);
}

class _DragBackground extends StatelessWidget {
  const _DragBackground({
    required this.child,
    required this.onToggleMaximize,
  });

  final Widget child;
  final VoidCallback onToggleMaximize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: onToggleMaximize,
      onPanStart: (_) => wm.windowManager.startDragging(),
      child: child,
    );
  }
}

class _ZoomCluster extends StatelessWidget {
  const _ZoomCluster({
    required this.tab,
    required this.palette,
    required this.l10n,
  });

  final DocumentTab tab;
  final GlassPalette palette;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final dark = palette.isDark;
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: dark
            ? Colors.black.withValues(alpha: 0.24)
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
          GlassIconButton(
            icon: AppIcons.zoomOut,
            tooltip: l10n.zoomOut,
            size: 12,
            boxSize: 22,
            onPressed: tab.zoomOut,
          ),
          ListenableBuilder(
            listenable: tab.controller,
            builder: (context, _) {
              final zoom =
                  tab.controller.isReady ? tab.controller.currentZoom : 1.0;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Text(
                  '${(zoom * 100).round()}%',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: palette.textPrimary,
                    fontFamily: 'KodeMono',
                  ),
                ),
              );
            },
          ),
          GlassIconButton(
            icon: AppIcons.zoomIn,
            tooltip: l10n.zoomIn,
            size: 12,
            boxSize: 22,
            onPressed: tab.zoomIn,
          ),
          Container(
            width: 1,
            height: 12,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            color: dark
                ? Colors.white.withValues(alpha: 0.18)
                : Colors.black.withValues(alpha: 0.12),
          ),
          GlassIconButton(
            icon: AppIcons.fitWidth,
            tooltip: l10n.fitWidth,
            size: 12,
            boxSize: 22,
            onPressed: tab.fitWidth,
          ),
          GlassIconButton(
            icon: AppIcons.fitPage,
            tooltip: l10n.fitPage,
            size: 12,
            boxSize: 22,
            onPressed: tab.fitPage,
          ),
        ],
      ),
    );
  }
}

class _WindowButtons extends StatelessWidget {
  const _WindowButtons({
    required this.isMaximized,
    required this.onToggleMaximize,
    required this.palette,
  });

  final bool isMaximized;
  final VoidCallback onToggleMaximize;
  final GlassPalette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _WindowButton(
          icon: AppIcons.minimize,
          onTap: WindowService.minimize,
          palette: palette,
        ),
        const SizedBox(width: 4),
        _WindowButton(
          icon: isMaximized ? AppIcons.restore : AppIcons.maximize,
          onTap: onToggleMaximize,
          palette: palette,
        ),
        const SizedBox(width: 4),
        _WindowButton(
          icon: AppIcons.close,
          onTap: WindowService.close,
          hoverColor: const Color(0xFFE81123),
          iconColor: Colors.white,
          palette: palette,
        ),
      ],
    );
  }
}

class _WindowButton extends StatefulWidget {
  const _WindowButton({
    required this.icon,
    required this.onTap,
    required this.palette,
    this.hoverColor,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color? hoverColor;
  final Color? iconColor;
  final GlassPalette palette;

  @override
  State<_WindowButton> createState() => _WindowButtonState();
}

class _WindowButtonState extends State<_WindowButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final dark = p.isDark;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: GlassMotion.fast,
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _hover
                ? (widget.hoverColor ?? p.hover)
                : (dark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.05)),
            border: Border.all(
              color: dark
                  ? Colors.white.withValues(alpha: _hover ? 0.28 : 0.14)
                  : Colors.black.withValues(alpha: _hover ? 0.18 : 0.09),
            ),
          ),
          child: Icon(
            widget.icon,
            size: 12,
            color: _hover && widget.iconColor != null
                ? widget.iconColor
                : p.textPrimary,
          ),
        ),
      ),
    );
  }
}
