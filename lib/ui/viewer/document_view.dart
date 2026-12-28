import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/glass.dart';
import '../../engine/save_service.dart';
import '../../l10n/app_localizations.dart';
import '../../state/editor_state.dart';
import '../../state/tabs_state.dart';
import '../markup/markup_overlay.dart';
import '../markup/markup_pill.dart';
import '../viewer/night_mode_filter.dart';
import '../viewer/page_indicator_pill.dart';
import '../viewer/search_bar.dart';

/// Visor pdfrx de una pestaña, con todos los parámetros de la app.
class DocumentView extends StatefulWidget {
  const DocumentView({
    super.key,
    required this.tab,
    required this.tabsState,
    this.isActive = true,
  });

  final DocumentTab tab;
  final TabsState tabsState;
  final bool isActive;

  @override
  State<DocumentView> createState() => _DocumentViewState();
}

class _DocumentViewState extends State<DocumentView> {
  final PageRectRegistry _pageRects = PageRectRegistry();
  late final PdfLinkHandlerParams _linkHandlerParams =
      PdfLinkHandlerParams(onLinkTap: _handleLink);
  late bool _nightReading;

  @override
  void initState() {
    super.initState();
    _nightReading = widget.tabsState.appState.nightReading;
    widget.tabsState.appState.addListener(_onAppStateChanged);
    // Carga las marcas existentes del archivo (para overlays).
    loadMarksForTab(widget.tab);
  }

  @override
  void didUpdateWidget(covariant DocumentView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabsState.appState != widget.tabsState.appState) {
      oldWidget.tabsState.appState.removeListener(_onAppStateChanged);
      _nightReading = widget.tabsState.appState.nightReading;
      widget.tabsState.appState.addListener(_onAppStateChanged);
    }
  }

  @override
  void dispose() {
    widget.tabsState.appState.removeListener(_onAppStateChanged);
    super.dispose();
  }

  void _onAppStateChanged() {
    final next = widget.tabsState.appState.nightReading;
    if (next != _nightReading && mounted) {
      setState(() => _nightReading = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tab = widget.tab;
    final l10n = AppLocalizations.of(context)!;
    final viewMode = tab.effectiveViewMode(widget.tabsState.viewMode);

    return AnimatedBuilder(
      animation: tab.editor,
      builder: (context, _) {
        final hasActiveTool = tab.editor.tool != MarkupTool.none;
        return Container(
          color: Colors.transparent,
          child: PdfViewer(
            tab.docRef,
            key: ValueKey('viewer-${tab.path}-${tab.reloadToken}'),
            controller: tab.controller,
            initialPageNumber: tab.initialPage,
            params: PdfViewerParams(
              isVisible: widget.isActive,
              backgroundColor: Colors.transparent,
              pageDropShadow: BoxShadow(
                blurRadius: 12,
                offset: const Offset(0, 3),
                color: Colors.black.withValues(alpha: 0.28),
              ),
              boundaryMargin: const EdgeInsets.all(48),
              imageCacheBudget: widget.tabsState.sharedImageCacheBudget,
              maxImageBytesCachedOnMemory: 48 * 1024 * 1024,
              horizontalCacheExtent: 0.25,
              verticalCacheExtent: 0.45,
              onePassRenderingSizeThreshold: 1600,
              sizeDelegateProvider: const PdfViewerSizeDelegateProviderLegacy(
                minScale: 0.20,
                maxScale: 5.0,
                useAlternativeFitScaleAsMinScale: false,
              ),
              scrollByMouseWheel: 1.2,
              layoutStrategy: switch (viewMode) {
                ViewMode.continuous =>
                  const SequentialPagesLayout(spacing: 16, margin: 24),
                ViewMode.twoPages => const FacingPagesLayout(
                    margin: 24,
                    coverPage: false,
                    singlePagesFillAvailableWidth: false,
                  ),
                ViewMode.singlePage => const SequentialPagesLayout(
                    spacing: 16,
                    margin: 24,
                  ),
              },
              paging: (viewMode == ViewMode.singlePage ||
                      viewMode == ViewMode.twoPages)
                  ? const PdfPaging()
                  : null,
              // Con herramienta de marcado activa, bloqueamos paneo y selección
              // de texto para que el gesto vaya íntegro al lienzo de marcado.
              panEnabled: !hasActiveTool,
              textSelectionParams: PdfTextSelectionParams(
                enabled: !hasActiveTool,
                showContextMenuAutomatically: !hasActiveTool,
              ),
          matchTextColor: GlassColors.slateBlue.withValues(alpha: 0.30),
          activeMatchTextColor: GlassColors.slateBlue.withValues(alpha: 0.55),
          pagePaintCallbacks: [tab.searcher.pageTextMatchPaintCallback],
          pageOverlaysBuilder: (context, pageRect, page) => [
            buildPageOverlay(
              context,
              pageRect,
              page,
              tab: tab,
              registry: _pageRects,
            ),
          ],
          onGeneralTap: (context, controller, details) {
            // Clic sobre una marca (sin herramienta activa) -> menú.
            if (tab.editor.tool != MarkupTool.none) return false;
            if (details.type != PdfViewerGeneralTapType.tap) return false;
            showMarkContextMenu(
                context, tab, _pageRects, details.localPosition);
            return false;
          },
          onSecondaryTapUp: (details) {
            // Clic derecho sobre una marca -> eliminar.
            if (tab.editor.tool != MarkupTool.none) return;
            showMarkContextMenu(
                context, tab, _pageRects, details.localPosition);
          },
          onKey: (params, key, isRealKeyPress) {
            if (!isRealKeyPress) return false;
            final page = tab.currentPage;
            final step = viewMode == ViewMode.twoPages ? 2 : 1;
            switch (key) {
              case LogicalKeyboardKey.arrowLeft:
              case LogicalKeyboardKey.arrowUp:
              case LogicalKeyboardKey.pageUp:
                tab.goToPage(page - step);
                return true;
              case LogicalKeyboardKey.arrowRight:
              case LogicalKeyboardKey.arrowDown:
              case LogicalKeyboardKey.pageDown:
                tab.goToPage(page + step);
                return true;
              case LogicalKeyboardKey.home:
                tab.goToPage(1);
                return true;
              case LogicalKeyboardKey.end:
                tab.goToPage(tab.pageCount);
                return true;
            }
            return false;
          },
          pageImageColorFilter: _nightReading ? NightModeFilter.filter : null,
          linkHandlerParams: _linkHandlerParams,
          onViewerReady: (document, controller) {
            tab.markPageCount(document.pages.length);
            _loadOutline(document);
            if (!tab.initialFitApplied) {
              tab.initialFitApplied = true;
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                if (!mounted || !controller.isReady) return;
                await tab.applyAutoFit(
                  viewMode: viewMode,
                  duration: Duration.zero,
                );
              });
            }
          },
          onViewSizeChanged: (viewSize, oldViewSize, controller) {
            if (oldViewSize == null || viewSize == oldViewSize) return;
            if (tab.fitPreference == FitPreference.manual) return;
            Future.delayed(const Duration(milliseconds: 60), () async {
              if (!mounted || !controller.isReady) return;
              await tab.applyAutoFit(
                viewMode: tab.effectiveViewMode(widget.tabsState.viewMode),
                duration: const Duration(milliseconds: 140),
              );
            });
          },
          onPageChanged: (pageNumber) {
            if (pageNumber != null) tab.setPage(pageNumber);
          },
          onDocumentLoadFinished: (documentRef, loadSucceeded) {
            if (!loadSucceeded && !tab.loadFailed) {
              tab.setLoadFailed(const LoadFailure());
            }
          },
          errorBannerBuilder: (context, error, stackTrace, documentRef) =>
              _ErrorBanner(message: _errorMessage(context, error, l10n)),
          loadingBannerBuilder: (context, bytesDownloaded, totalBytes) =>
              const SizedBox.shrink(),
          viewerOverlayBuilder: (context, size, handleLinkTap) => [
            Positioned(
              bottom: 14,
              right: 14,
              child: PageIndicatorPill(tab: tab),
            ),
            if (tab.searchVisible) SearchBarPanel(tab: tab),
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: MarkupPill(tab: tab),
              ),
            ),
          ],
        ),
      ),
    );
      },
    );
  }

  void _handleLink(PdfLink link) async {
    final tab = widget.tab;
    if (link.url != null) {
      final uri = link.url!;
      if (uri.scheme == 'http' || uri.scheme == 'https') {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } else if (link.dest != null) {
      await tab.goToDest(link.dest);
    }
  }

  void _loadOutline(PdfDocument document) async {
    final tab = widget.tab;
    try {
      final nodes = await document.loadOutline();
      tab.setOutline(nodes);
    } catch (_) {
      tab.setOutline(const []);
    }
  }

  String _errorMessage(
      BuildContext context, Object error, AppLocalizations l10n) {
    if (error is PdfPasswordException) return l10n.errorPasswordMessage;
    if (error.toString().contains('password')) {
      return l10n.errorPasswordMessage;
    }
    return l10n.errorDamaged;
  }
}

/// Marcador de fallo de carga para distinguirlo de errores de render.
class LoadFailure implements Exception {
  const LoadFailure();
}

/// Banner de error de vidrio con reintento.
class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 18),
        child: GlassPanel(
          floating: true,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          color: p.cardActive,
          radius: GlassRadius.button,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.alert, size: 16, color: p.danger),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  message,
                  style:
                      TextStyle(fontSize: 13, color: p.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
