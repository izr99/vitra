import 'package:flutter/material.dart';

import '../../core/glass.dart';
import '../../l10n/app_localizations.dart';
import '../../state/tabs_state.dart';
import 'search_bar.dart';

/// Indicador discreto de página (esquina inferior derecha del visor).
class PageIndicatorPill extends StatelessWidget {
  const PageIndicatorPill({super.key, required this.tab});

  final DocumentTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = GlassPalette.of(context);
    final dark = p.isDark;
    return AnimatedBuilder(
      animation: Listenable.merge([tab, tab.controller]),
      builder: (context, _) {
        if (!tab.controller.isReady) return const SizedBox.shrink();
        final page = tab.currentPage;
        final total = tab.pageCount;
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => showGoToPageDialog(context, tab),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
              decoration: BoxDecoration(
                color: p.cardActive,
                borderRadius: BorderRadius.circular(GlassRadius.pill),
                border: Border.all(
                  color: dark
                      ? Colors.white.withValues(alpha: 0.20)
                      : Colors.black.withValues(alpha: 0.10),
                ),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                    color: Colors.black.withValues(alpha: dark ? 0.30 : 0.12),
                  ),
                ],
              ),
              child: Text(
                l10n.pageIndicator(page, total),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: p.textPrimary,
                  fontFamily: 'KodeMono',
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
