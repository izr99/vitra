import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/glass.dart';
import '../../l10n/app_localizations.dart';
import '../../state/tabs_state.dart';

/// Barra de búsqueda flotante de vidrio (Ctrl+F).
class SearchBarPanel extends StatefulWidget {
  const SearchBarPanel({super.key, required this.tab});

  final DocumentTab tab;

  @override
  State<SearchBarPanel> createState() => _SearchBarPanelState();
}

class _SearchBarPanelState extends State<SearchBarPanel> {
  late final TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _runSearch(String pattern) {
    _debounce?.cancel();
    if (pattern.trim().isEmpty) {
      widget.tab.searcher.resetTextSearch();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () {
      widget.tab.searcher.startTextSearch(
        pattern.trim(),
        caseInsensitive: true,
        goToFirstMatch: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final searcher = widget.tab.searcher;
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 5, 6, 5),
          decoration: BoxDecoration(
            color: p.cardActive,
            borderRadius: BorderRadius.circular(GlassRadius.pill),
            border: Border.all(color: p.border),
            boxShadow: [
              BoxShadow(
                blurRadius: 16,
                offset: const Offset(0, 6),
                color: Colors.black.withValues(alpha: p.isDark ? 0.36 : 0.14),
              ),
            ],
          ),
          child: AnimatedBuilder(
            animation: searcher,
            builder: (context, _) {
              final matches = searcher.matches.length;
              final current = searcher.currentIndex;
              final searching = searcher.isSearching;
              String status;
              if (searching && current == null) {
                status = l10n.searchSearching;
              } else if (matches == 0) {
                status = searcher.pattern == null
                    ? ''
                    : l10n.searchNoResults;
              } else if (current == null) {
                status = l10n.searchCount(0, matches);
              } else {
                status = l10n.searchCount(current + 1, matches);
              }
              return SizedBox(
                width: 380,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        autofocus: true,
                        onChanged: _runSearch,
                        onSubmitted: (_) => searcher.goToNextMatch(),
                        style: TextStyle(
                            fontSize: 13,
                            color: p.textPrimary,
                            fontFamily: 'KodeMono'),
                        cursorColor: p.accent,
                        decoration: InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          hintText: l10n.searchPlaceholder,
                          hintStyle: TextStyle(
                              fontSize: 13,
                              color: p.textSecondary,
                              fontFamily: 'KodeMono'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedSwitcher(
                      duration: GlassMotion.fast,
                      child: Text(
                        status,
                        key: ValueKey(status),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: p.textSecondary,
                          fontFeatures: const [
                            FontFeature.tabularFigures()
                          ],
                          fontFamily: 'KodeMono',
                        ),
                      ),
                    ),
                    GlassIconButton(
                      icon: AppIcons.chevronRight,
                      tooltip: l10n.searchNext,
                      size: 14,
                      boxSize: 26,
                      onPressed:
                          matches > 0 ? () => searcher.goToNextMatch() : null,
                    ),
                    GlassIconButton(
                      icon: AppIcons.chevronLeft,
                      tooltip: l10n.searchPrevious,
                      size: 14,
                      boxSize: 26,
                      onPressed:
                          matches > 0 ? () => searcher.goToPrevMatch() : null,
                    ),
                    GlassIconButton(
                      icon: AppIcons.close,
                      tooltip: l10n.searchClose,
                      size: 14,
                      boxSize: 26,
                      onPressed: () {
                        searcher.stopTextSearch();
                        widget.tab.setSearchVisible(false);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Diálogo "Ir a página" (Ctrl+G).
Future<void> showGoToPageDialog(
    BuildContext context, DocumentTab tab) async {
  final l10n = AppLocalizations.of(context)!;
  final p = GlassPalette.of(context);
  final controller = TextEditingController(text: '${tab.currentPage}');
  final focus = FocusNode();
  await showDialog<void>(
    context: context,
    barrierColor: Colors.black38,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: Colors.transparent,
      contentPadding: EdgeInsets.zero,
      content: GlassPanel(
        floating: true,
        padding: const EdgeInsets.all(20),
        color: p.brightness == Brightness.dark
            ? GlassColors.darkCardActive
            : GlassColors.lightCardActive,
        child: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.goToPageTitle,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary),
              ),
              const SizedBox(height: 14),
              GlassTextField(
                controller: controller,
                focusNode: focus,
                autofocus: true,
                prefixIcon: AppIcons.goToPage,
                hint: l10n.goToPageLabel,
                onSubmitted: (value) {
                  final page = int.tryParse(value.trim());
                  Navigator.of(dialogContext).pop();
                  if (page != null) tab.goToPage(page);
                },
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GhostButton(
                    label: l10n.commonCancel,
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                  const SizedBox(width: 8),
                  PrimaryButton(
                    label: l10n.goToPageAction,
                    onPressed: () {
                      final page = int.tryParse(controller.text.trim());
                      Navigator.of(dialogContext).pop();
                      if (page != null) tab.goToPage(page);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  ).whenComplete(() => focus.dispose());
}
