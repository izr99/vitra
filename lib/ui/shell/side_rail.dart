import 'package:flutter/material.dart';

import '../../core/glass.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/tabs_state.dart';
import '../dialogs/settings_panel.dart';

/// Dock vertical flotante en cápsula: navegación limpia superior y acceso a
/// ajustes en la base.
class SideRail extends StatelessWidget {
  const SideRail({
    super.key,
    required this.tabsState,
    required this.appState,
  });

  final TabsState tabsState;
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: Listenable.merge([tabsState, appState]),
      builder: (context, _) {
        final hasTab = tabsState.hasTabs;
        final thumbnailsActive = hasTab &&
            tabsState.sidePanelOpen &&
            tabsState.sidePanel == SidePanelKind.thumbnails;
        final outlineActive = hasTab &&
            tabsState.sidePanelOpen &&
            tabsState.sidePanel == SidePanelKind.outline;
        final markupActive = hasTab &&
            tabsState.sidePanelOpen &&
            tabsState.sidePanel == SidePanelKind.markup;

        return LiquidGlass(
          radius: 30,
          sigma: 6,
          floating: true,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 9),
          child: SizedBox(
            width: 42,
            child: Column(
              children: [
                // 1) Inicio / Miniaturas (azul cobalto activo).
                CircularGlassButton(
                  icon: hasTab ? AppIcons.thumbnails : AppIcons.home,
                  tooltip: hasTab ? l10n.panelThumbnails : l10n.appTitle,
                  active: !hasTab || thumbnailsActive,
                  onPressed: hasTab
                      ? () => tabsState.setSidePanel(SidePanelKind.thumbnails)
                      : () {},
                ),
                const SizedBox(height: 12),

                // 2) Índice.
                CircularGlassButton(
                  icon: AppIcons.outline,
                  tooltip: l10n.panelOutline,
                  active: outlineActive,
                  onPressed: hasTab
                      ? () => tabsState.setSidePanel(SidePanelKind.outline)
                      : null,
                ),
                const SizedBox(height: 12),

                // 3) Marcado / Edición.
                CircularGlassButton(
                  icon: AppIcons.markup,
                  tooltip: l10n.panelMarkup,
                  active: markupActive,
                  onPressed: hasTab
                      ? () => tabsState.setSidePanel(SidePanelKind.markup)
                      : null,
                ),

                const Spacer(),

                // 4) Ajustes en la base del dock lateral.
                CircularGlassButton(
                  icon: AppIcons.settings,
                  tooltip: l10n.panelSettings,
                  onPressed: () => showSettingsPanel(context, appState),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
