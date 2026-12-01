import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/glass.dart';
import '../../engine/editor_ops.dart';
import '../../engine/save_service.dart';
import '../../l10n/app_localizations.dart';
import '../../state/tabs_state.dart';

/// Panel de miniaturas: carga perezosa, resaltado de página actual,
/// arrastrar para reordenar y menú contextual (rotar/eliminar).
class ThumbnailsPanel extends StatelessWidget {
  const ThumbnailsPanel({super.key, required this.tabsState});

  final TabsState tabsState;

  @override
  Widget build(BuildContext context) {
    final tab = tabsState.active!;
    final l10n = AppLocalizations.of(context)!;
    final p = GlassPalette.of(context);
    return PdfDocumentViewBuilder(
      documentRef: tab.docRef,
      builder: (context, document) {
        if (document == null) {
          return const Center(
              child: CircularProgressIndicator(strokeWidth: 2));
        }
        final count = document.pages.length;
        return ReorderableListView.builder(
          padding: const EdgeInsets.all(12),
                itemCount: count,
                itemExtent: 176,
                buildDefaultDragHandles: true,
                onReorder: (oldIndex, newIndex) async {
                  final target =
                      newIndex > oldIndex ? newIndex - 1 : newIndex;
                  if (target == oldIndex) return;
                  try {
                    await SaveService.applyPageOp(
                      tab,
                      EditOpData(
                        kind: OpKind.movePage,
                        pageIndex: oldIndex,
                        argInt: target,
                      ),
                      l10n,
                    );
                  } catch (_) {}
                },
                proxyDecorator: (child, index, animation) {
                  return AnimatedBuilder(
                    animation: animation,
                    builder: (context, _) {
                      final v = Curves.easeOut.transform(
                          animation.value.clamp(0.0, 1.0));
                      return Transform.scale(
                        scale: 1 + 0.04 * v,
                        child: Material(
                          color: Colors.transparent,
                          elevation: 6 * v,
                          borderRadius:
                              BorderRadius.circular(GlassRadius.card),
                          child: child,
                        ),
                      );
                    },
                  );
                },
                itemBuilder: (context, index) {
                  return ThumbnailTile(
                    key: ValueKey(
                        'thumb-${tab.path}-${tab.reloadToken}-$index'),
                    tab: tab,
                    document: document,
                    pageNumber: index + 1,
                  );
                },
              );
            },
            errorBuilder: (context, error, stackTrace) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.errorOpenFailed,
                style: TextStyle(fontSize: 12, color: p.textSecondary),
              ),
            ),
          );
  }
}

class ThumbnailTile extends StatelessWidget {
  const ThumbnailTile({
    super.key,
    required this.tab,
    required this.document,
    required this.pageNumber,
  });

  final DocumentTab tab;
  final PdfDocument document;
  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: tab,
      builder: (context, _) {
        final isSelected = tab.currentPage == pageNumber;
        final page = document.pages[pageNumber - 1];
        final aspect =
            (page.width > 0 && page.height > 0) ? page.width / page.height : 0.72;
        return GestureDetector(
          onTap: () => tab.goToPage(pageNumber),
          onSecondaryTapUp: (details) =>
              _showContextMenu(context, details.globalPosition, l10n),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
            decoration: BoxDecoration(
              color: isSelected ? p.hover : Colors.transparent,
              borderRadius: BorderRadius.circular(GlassRadius.card),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: aspect,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isSelected
                                ? GlassColors.electricBlue
                                : (p.isDark
                                    ? Colors.white.withValues(alpha: 0.22)
                                    : Colors.black.withValues(alpha: 0.14)),
                            width: isSelected ? 2.0 : 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: isSelected ? 10 : 6,
                              offset: const Offset(0, 2),
                              color: Colors.black.withValues(
                                  alpha: isSelected ? 0.30 : 0.18),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: PdfPageView(
                            document: document,
                            pageNumber: pageNumber,
                            alignment: Alignment.center,
                            maximumDpi: 96,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$pageNumber',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: isSelected ? GlassColors.electricBlue : p.textSecondary,
                    fontFamily: 'KodeMono',
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showContextMenu(
      BuildContext context, Offset position, AppLocalizations l10n) async {
    await GlassContextMenu.show(
      context: context,
      position: position,
      actions: [
        (
          AppIcons.rotateCw,
          l10n.rotatePageRight,
          () => _applyOp(
                context,
                EditOpData(
                  kind: OpKind.rotatePage,
                  pageIndex: pageNumber - 1,
                  argInt: 90,
                ),
                l10n,
              ),
        ),
        (
          AppIcons.rotateCcw,
          l10n.rotatePageLeft,
          () => _applyOp(
                context,
                EditOpData(
                  kind: OpKind.rotatePage,
                  pageIndex: pageNumber - 1,
                  argInt: -90,
                ),
                l10n,
              ),
        ),
        (
          AppIcons.trash,
          l10n.deletePage,
          () => _confirmDelete(context, l10n),
        ),
      ],
    );
  }

  Future<void> _applyOp(
      BuildContext context, EditOpData op, AppLocalizations l10n) async {
    try {
      await SaveService.applyPageOp(tab, op, l10n);
    } catch (_) {}
  }

  Future<void> _confirmDelete(
      BuildContext context, AppLocalizations l10n) async {
    final p = GlassPalette.of(context);
    final confirmed = await showDialog<bool>(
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
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.deletePageConfirm(pageNumber),
                  style: TextStyle(
                      fontSize: 13.5,
                      color: p.textPrimary,
                      height: 1.4,
                      fontFamily: 'KodeMono'),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GhostButton(
                      label: l10n.commonCancel,
                      onPressed: () =>
                          Navigator.of(dialogContext).pop(false),
                    ),
                    const SizedBox(width: 8),
                    GhostButton(
                      label: l10n.commonDelete,
                      danger: true,
                      onPressed: () =>
                          Navigator.of(dialogContext).pop(true),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (confirmed != true) return;
    if (document.pages.length <= 1) return;
    try {
      await SaveService.applyPageOp(
        tab,
        EditOpData(
          kind: OpKind.removePage,
          pageIndex: pageNumber - 1,
        ),
        l10n,
      );
    } catch (_) {}
  }
}
