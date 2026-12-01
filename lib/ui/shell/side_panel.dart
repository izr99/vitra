import 'package:flutter/material.dart';

import '../../core/glass.dart';
import '../../state/tabs_state.dart';
import '../markup/markup_panel.dart';
import '../panels/outline_panel.dart';
import '../panels/thumbnails_panel.dart';

/// Panel lateral integrado dentro del lienzo principal de vidrio mate.
class SidePanel extends StatelessWidget {
  const SidePanel({super.key, required this.tabsState});

  final TabsState tabsState;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final dark = p.isDark;
    return AnimatedBuilder(
      animation: tabsState,
      builder: (context, _) {
        final open = tabsState.sidePanelOpen && tabsState.hasTabs;
        return AnimatedContainer(
          duration: GlassMotion.normal,
          curve: GlassMotion.emphasized,
          width: open ? 236 : 0,
          child: open
              ? ClipRect(
                  child: Container(
                    decoration: BoxDecoration(
                      color: dark
                          ? Colors.black.withValues(alpha: 0.04)
                          : Colors.white.withValues(alpha: 0.08),
                      border: Border(
                        right: BorderSide(
                          color: dark
                              ? Colors.white.withValues(alpha: 0.14)
                              : GlassColors.ink.withValues(alpha: 0.12),
                          width: 1,
                        ),
                      ),
                    ),
                    child: switch (tabsState.sidePanel) {
                      SidePanelKind.thumbnails => ThumbnailsPanel(
                          tabsState: tabsState,
                        ),
                      SidePanelKind.outline => OutlinePanel(
                          tabsState: tabsState,
                        ),
                      SidePanelKind.markup => MarkupPanel(
                          tabsState: tabsState,
                        ),
                    },
                  ),
                )
              : null,
        );
      },
    );
  }
}
