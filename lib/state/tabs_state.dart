import 'dart:async';
import 'dart:io';
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';
import 'package:pdfrx/pdfrx.dart';

import '../engine/editor_ops.dart';
import '../platform/password_provider.dart';
import 'app_state.dart';
import 'editor_state.dart';

/// Modo de vista del documento.
enum ViewMode { continuous, singlePage, twoPages }

/// Modo de ajuste automático al cambiar tamaño de ventana o maximizar.
enum FitPreference { auto, fitPage, fitWidth, manual }

/// Una pestaÃ±a = un documento abierto, con su propio controller/estado.
class DocumentTab extends ChangeNotifier {
  DocumentTab({
    required this.path,
    required this.appState,
    required this.passwordProvider,
    int initialPage = 1,
  })  : title = path.split(Platform.pathSeparator).last,
        _initialPage = initialPage {
    controller = PdfViewerController();
    searcher = PdfTextSearcher(controller);
    editor = EditorState(tabPath: path);
    // Sincroniza el indicador de "cambios sin guardar" con el editor.
    editor.addListener(() => setDirty(editor.hasEdits));
    _buildDocRef();
  }

  final String path;
  final String title;
  final AppState appState;
  final DialogPasswordProvider passwordProvider;

  late PdfViewerController controller;

  /// Buscador de texto (se crea junto a la pestaÃ±a para que su
  /// pagePaintCallback sea estable en los params del visor).
  late final PdfTextSearcher searcher;

  /// Estado de ediciÃ³n (marcas, deshacer/rehacer, herramienta).
  late final EditorState editor;

  /// Campos AcroForm rellenables extraídos del documento.
  List<FormExtractData> formFields = [];
  final ValueNotifier<int> formRevision = ValueNotifier<int>(0);

  /// Barra de bÃºsqueda visible.
  bool searchVisible = false;

  PdfDocumentRef? _docRef;

  /// Token para forzar recarga del visor (tras guardar, o reintentos).
  int reloadToken = 0;

  int _initialPage;
  int currentPage = 1;
  int pageCount = 0;
  bool dirty = false;
  bool initialFitApplied = false;
  FitPreference fitPreference = FitPreference.auto;
  bool loadFailed = false;
  Object? lastError;
  List<PdfOutlineNode> outline = [];
  bool outlineLoaded = false;
  bool isRotatedView = false;

  ViewMode? _viewModeOverride;

  /// Modo de vista propio de la pestaÃ±a o el global.
  ViewMode effectiveViewMode(ViewMode global) =>
      _viewModeOverride ?? global;

  int get initialPage => _initialPage;
  set initialPage(int value) {
    _initialPage = value;
    currentPage = value;
  }

  PdfDocumentRef get docRef => _docRef!;

  void _buildDocRef() {
    _docRef = PdfDocumentRefFile(
      path,
      passwordProvider: passwordProvider.forDocument(path),
      firstAttemptByEmptyPassword: true,
      useProgressiveLoading: false,
    );
  }

  /// Fuerza la recarga del documento (nuevo ref + nuevo token).
  void reload({int? page}) {
    if (page != null) _initialPage = page;
    reloadToken++;
    loadFailed = false;
    lastError = null;
    outline = [];
    outlineLoaded = false;
    initialFitApplied = false; // re-ajustar a ancho en el nuevo visor
    _buildDocRef();
    notifyListeners();
  }

  void setViewModeOverride(ViewMode? mode) {
    if (_viewModeOverride == mode) return;
    _viewModeOverride = mode;
    notifyListeners();
  }

  void setPage(int page) {
    if (page == currentPage) return;
    currentPage = page;
    appState.updateRecentPage(path, page);
    notifyListeners();
  }

  void markPageCount(int count) {
    if (pageCount == count) return;
    pageCount = count;
    notifyListeners();
  }

  void setDirty(bool value) {
    if (dirty == value) return;
    dirty = value;
    notifyListeners();
  }

  void setOutline(List<PdfOutlineNode> nodes) {
    outline = nodes;
    outlineLoaded = true;
    notifyListeners();
  }

  void setLoadFailed(Object error) {
    loadFailed = true;
    lastError = error;
    notifyListeners();
  }

  void setSearchVisible(bool value) {
    if (searchVisible == value) return;
    searchVisible = value;
    notifyListeners();
  }

  void toggleSearch() => setSearchVisible(!searchVisible);

  Future<void> goToPage(int page, {Duration? duration}) async {
    if (!controller.isReady) return;
    final clamped = page.clamp(1, pageCount == 0 ? page : pageCount);
    await controller.goToPage(
      pageNumber: clamped,
      duration: duration ?? const Duration(milliseconds: 220),
    );
  }

  Future<void> goToDest(PdfDest? dest) async {
    if (!controller.isReady) return;
    await controller.goToDest(dest);
  }

  Future<void> zoomIn() async {
    if (!controller.isReady) return;
    fitPreference = FitPreference.manual;
    final cur = controller.currentZoom;
    // Pasos limpios de 10% en 10% (20% .. 500%).
    final next = (((cur + 0.005) * 10).floor() + 1) / 10.0;
    await controller.setZoom(
      controller.centerPosition,
      next.clamp(0.20, 5.00),
    );
  }

  Future<void> zoomOut() async {
    if (!controller.isReady) return;
    fitPreference = FitPreference.manual;
    final cur = controller.currentZoom;
    final prev = (((cur - 0.005) * 10).ceil() - 1) / 10.0;
    await controller.setZoom(
      controller.centerPosition,
      prev.clamp(0.20, 5.00),
    );
  }

  Future<void> fitWidth({Duration? duration}) async {
    if (!controller.isReady) return;
    fitPreference = FitPreference.fitWidth;
    final matrix = controller.calcMatrixFitWidthForPage(
      pageNumber: controller.pageNumber ?? currentPage,
    );
    if (matrix != null) {
      await controller.goTo(
        matrix,
        duration: duration ?? const Duration(milliseconds: 200),
      );
    }
  }

  Future<void> fitPage({Duration? duration}) async {
    if (!controller.isReady) return;
    fitPreference = FitPreference.fitPage;
    final matrix = controller.calcMatrixForFit(
      pageNumber: controller.pageNumber ?? currentPage,
    );
    if (matrix != null) {
      await controller.goTo(
        matrix,
        duration: duration ?? const Duration(milliseconds: 200),
      );
    }
  }

  /// Reajusta el zoom automáticamente según el tamaño de la ventana y el modo
  /// de vista (en pantalla completa escala la hoja cómodamente ~115–125%).
  Future<void> applyAutoFit({
    ViewMode viewMode = ViewMode.singlePage,
    Duration duration = Duration.zero,
  }) async {
    if (!controller.isReady) return;
    switch (fitPreference) {
      case FitPreference.auto:
        final pageNum =
            (controller.pageNumber ?? currentPage).clamp(1, controller.pageCount);
        final pageRect = controller.layout.pageLayouts[pageNum - 1];
        final viewSize = controller.viewSize;
        if (pageRect.width <= 0 ||
            pageRect.height <= 0 ||
            viewSize.width <= 0 ||
            viewSize.height <= 0) {
          return;
        }
        if (viewMode == ViewMode.twoPages) {
          final spreadW = pageRect.width * 2 + 24;
          final zoomW = (viewSize.width - 48) / spreadW;
          final zoomH = (viewSize.height - 40) / pageRect.height;
          final zoom =
              (zoomW < zoomH ? zoomW : zoomH).clamp(0.40, 2.00).toDouble();
          final docCenterX = controller.layout.documentSize.width / 2;
          final yCenter = pageRect.top + (viewSize.height / 2 - 20) / zoom;
          final matrix = controller.calcMatrixFor(
            Offset(docCenterX, yCenter),
            zoom: zoom,
            viewSize: viewSize,
          );
          await controller.goTo(matrix, duration: duration);
        } else {
          // Ajuste cómodo de lectura: aprovecha el ancho real del viewport
          // (en ventana maximizada ~120%, en ventana normal ~90–100%) sin
          // encoger la hoja a 74% por márgenes verticales.
          final fitWidthZoom = (viewSize.width - 48) / pageRect.width;
          final fitPageZoom = (viewSize.height - 40) / pageRect.height;
          final targetRatio = viewSize.width >= 1100 ? 0.56 : 0.65;
          final comfortableZoom =
              (viewSize.width * targetRatio) / pageRect.width;
          final maxAuto = fitWidthZoom < 1.20 ? fitWidthZoom : 1.20;
          final minAuto = fitPageZoom < maxAuto ? fitPageZoom : maxAuto;
          final zoom = comfortableZoom
              .clamp(minAuto, maxAuto)
              .clamp(0.40, 1.20)
              .toDouble();
          final yOffset = (viewSize.height / 2 - 20) / zoom;
          final anchor = zoom > fitPageZoom
              ? pageRect.topCenter.translate(0, yOffset)
              : pageRect.center;
          final matrix = controller.calcMatrixFor(
            anchor,
            zoom: zoom,
            viewSize: viewSize,
          );
          await controller.goTo(matrix, duration: duration);
        }
      case FitPreference.fitPage:
        await fitPage(duration: duration);
      case FitPreference.fitWidth:
        await fitWidth(duration: duration);
      case FitPreference.manual:
        break;
    }
  }

  void setFormFields(List<FormExtractData> fields) {
    formFields = fields;
    formRevision.value++;
  }

  void rotateView() {
    isRotatedView = !isRotatedView;
    notifyListeners();
  }

  void disposeTab() {
    formFields = const [];
    outline = const [];
    formRevision.dispose();
    searcher.dispose();
    editor.dispose();
    // PdfViewerController no expone dispose; soltar referencias es suficiente.
  }
}

/// Conjunto de pestaÃ±as + modo de vista global.
class TabsState extends ChangeNotifier {
  TabsState({required this.appState, required this.passwordProvider});

  final AppState appState;
  final DialogPasswordProvider passwordProvider;
  final PdfImageCacheBudget sharedImageCacheBudget =
      PdfImageCacheBudget(maximumBytes: 48 * 1024 * 1024);
  final List<DocumentTab> tabs = [];
  int activeIndex = -1;
  ViewMode viewMode = ViewMode.singlePage;
  bool sidePanelOpen = true;
  SidePanelKind sidePanel = SidePanelKind.thumbnails;
  bool presentationMode = false;

  void setPresentationMode(bool value) {
    if (presentationMode == value) return;
    presentationMode = value;
    notifyListeners();
  }

  void togglePresentation() {
    if (!hasTabs) return;
    setPresentationMode(!presentationMode);
  }

  DocumentTab? get active =>
      (activeIndex >= 0 && activeIndex < tabs.length) ? tabs[activeIndex] : null;

  bool get hasTabs => tabs.isNotEmpty;

  void setViewMode(ViewMode mode) {
    if (viewMode == mode) return;
    viewMode = mode;
    notifyListeners();
  }

  void toggleSidePanel() {
    sidePanelOpen = !sidePanelOpen;
    notifyListeners();
  }

  void setSidePanel(SidePanelKind kind) {
    if (sidePanel == kind && sidePanelOpen) {
      sidePanelOpen = false;
    } else {
      sidePanel = kind;
      sidePanelOpen = true;
    }
    notifyListeners();
  }

  /// Abre un archivo (o activa la pestaÃ±a si ya estÃ¡ abierto).
  /// Devuelve la pestaÃ±a resultante.
  DocumentTab? openFile(String path, {int? page}) {
    final file = File(path);
    if (!file.existsSync()) return null;
    final normalized = file.absolute.path;
    final existing = tabs.indexWhere((t) => t.path == normalized);
    if (existing != -1) {
      activeIndex = existing;
      notifyListeners();
      return tabs[existing];
    }
    final lastPage = appState.addRecent(normalized);
    final tab = DocumentTab(
      path: normalized,
      appState: appState,
      passwordProvider: passwordProvider,
      initialPage: page ?? lastPage,
    );
    tabs.add(tab);
    activeIndex = tabs.length - 1;
    notifyListeners();
    return tab;
  }

void openArgs(List<String> args) {
    for (final arg in args) {
      final lower = arg.toLowerCase();
      if (kDebugMode) {
        debugPrint('OPEN_ARGS: "$arg" exists=${File(arg).existsSync()}');
      }
      if (lower.endsWith('.pdf') && !lower.startsWith('-')) {
        final tab = openFile(arg);
        tab?.notifyListeners();
      }
    }
  }

  void setActive(int index) {
    if (index < 0 || index >= tabs.length) return;
    activeIndex = index;
    notifyListeners();
  }

  void activate(DocumentTab tab) {
    final i = tabs.indexOf(tab);
    if (i != -1) setActive(i);
  }

  /// Cierra una pestaÃ±a y devuelve la pestaÃ±a que debe confirmarse antes
  /// (con cambios sin guardar), o null si se cerrÃ³ directamente.
  DocumentTab? requestClose(int index) {
    if (index < 0 || index >= tabs.length) return null;
    final tab = tabs[index];
    if (tab.dirty) return tab;
    _remove(index);
    return null;
  }

  void forceClose(int index) => _remove(index);

  void forceCloseTab(DocumentTab tab) {
    final i = tabs.indexOf(tab);
    if (i != -1) _remove(i);
  }

  void _remove(int index) {
    final tab = tabs.removeAt(index);
    tab.disposeTab();
    if (tabs.isEmpty) {
      activeIndex = -1;
    } else if (activeIndex >= tabs.length) {
      activeIndex = tabs.length - 1;
    } else if (activeIndex > index) {
      activeIndex--;
    } else if (activeIndex == index) {
      activeIndex = (index - 1).clamp(0, tabs.length - 1);
    }
    notifyListeners();
  }

  void closeOthers(int index) {
    final keep = tabs[index];
    for (final t in tabs.toList()) {
      if (t != keep) t.disposeTab();
    }
    tabs.removeWhere((t) => t != keep);
    activeIndex = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final t in tabs) {
      t.disposeTab();
    }
    tabs.clear();
    sharedImageCacheBudget.dispose();
    super.dispose();
  }

  void cycleTab(int delta) {
    if (tabs.isEmpty) return;
    activeIndex = (activeIndex + delta) % tabs.length;
    notifyListeners();
  }
}

/// Panel lateral activo.
enum SidePanelKind { thumbnails, outline, markup }
