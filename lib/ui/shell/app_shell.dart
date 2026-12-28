import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/legacy.dart' as wm;

import '../../core/glass.dart';
import '../../engine/print_service.dart';
import '../../engine/save_service.dart';
import '../../l10n/app_localizations.dart';
import '../../platform/window_service.dart';
import '../../state/app_state.dart';
import '../../state/open_requests.dart';
import '../../state/tabs_state.dart';
import '../home/home_view.dart';
import '../presentation/presentation_view.dart';
import '../viewer/document_view.dart';
import '../viewer/search_bar.dart';
import 'side_panel.dart';
import 'side_rail.dart';
import 'title_bar.dart';

/// Shell transparente mate flotante: sin fondo opaco (deja ver el escritorio
/// real detrás mediante Acrylic nativo), con cápsula superior, dock vertical
/// izquierdo y lienzo principal flotante.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.appState,
    required this.tabsState,
  });

  final AppState appState;
  final TabsState tabsState;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with wm.WindowListener {
  bool _isMaximized = false;
  bool _isDragOver = false;

  @override
  void initState() {
    super.initState();
    wm.windowManager.addListener(this);
    HardwareKeyboard.instance.addHandler(_handleGlobalArrowKeys);
    WindowService.isMaximized().then((v) {
      if (mounted) setState(() => _isMaximized = v);
    });
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleGlobalArrowKeys);
    wm.windowManager.removeListener(this);
    super.dispose();
  }

  /// Permite avanzar y retroceder páginas con flechas izquierda/derecha (y
  /// RePág/AvPág) en cualquier momento del lector normal sin depender del foco,
  /// excepto cuando el usuario está escribiendo en un campo de texto o en modo
  /// presentación (que gestiona sus propias teclas).
  bool _handleGlobalArrowKeys(KeyEvent event) {
    if (!mounted) return false;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;
    final tabs = widget.tabsState;
    if (tabs.presentationMode) return false;
    final tab = tabs.active;
    if (tab == null || !tab.controller.isReady) return false;

    // No interceptar si el usuario está escribiendo en Buscar / Ir a página / etc.
    final focusedWidget = FocusManager.instance.primaryFocus?.context?.widget;
    if (focusedWidget is EditableText) return false;
    // No interceptar si hay un diálogo/modal encima del lector.
    if (ModalRoute.of(context)?.isCurrent != true) return false;

    final viewMode = tab.effectiveViewMode(tabs.viewMode);
    final step = viewMode == ViewMode.twoPages ? 2 : 1;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.pageDown:
        tab.goToPage(tab.currentPage + step);
        return true;
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.pageUp:
        tab.goToPage(tab.currentPage - step);
        return true;
    }
    return false;
  }

  @override
  void onWindowMaximize() {
    if (mounted) setState(() => _isMaximized = true);
    _refitActiveTabSoon();
  }

  @override
  void onWindowUnmaximize() {
    if (mounted) setState(() => _isMaximized = false);
    _refitActiveTabSoon();
  }

  void _refitActiveTabSoon() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      final tab = widget.tabsState.active;
      if (tab == null || tab.fitPreference == FitPreference.manual) return;
      tab.applyAutoFit(
        viewMode: tab.effectiveViewMode(widget.tabsState.viewMode),
        duration: const Duration(milliseconds: 160),
      );
    });
  }

  void _toggleMaximize() => WindowService.toggleMaximize();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = GlassPalette.of(context);
    return wm.DragToResizeArea(
      resizeEdgeSize: _isMaximized ? 0 : 7,
      child: Shortcuts(
        shortcuts: _shortcuts(),
        child: Actions(
          actions: _actions(),
          child: Focus(
            autofocus: true,
            child: DropTarget(
              onDragEntered: (_) => setState(() => _isDragOver = true),
              onDragExited: (_) => setState(() => _isDragOver = false),
              onDragDone: (details) {
                setState(() => _isDragOver = false);
                OpenRequests.emit(
                  details.files.map((f) => f.path).toList(),
                );
              },
              child: Scaffold(
                // Transparencia real: deja ver el escritorio a través del
                // vidrio mate nativo del sistema operativo.
                backgroundColor: Colors.transparent,
                body: AnimatedBuilder(
                  animation: widget.tabsState,
                  builder: (context, _) => Stack(
                    children: [
                      // Cualquier zona libre del marco superior/huecos permite mover la ventana.
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 76,
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onDoubleTap: _toggleMaximize,
                          onPanStart: (_) => wm.windowManager.startDragging(),
                          child: const SizedBox.expand(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            // Cápsula superior flotante.
                            TitleBar(
                              appState: widget.appState,
                              tabsState: widget.tabsState,
                              isMaximized: _isMaximized,
                              onToggleMaximize: _toggleMaximize,
                            ),
                            const SizedBox(height: 12),

                            // Cuerpo: dock lateral flotante + lienzo principal.
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SideRail(
                                    tabsState: widget.tabsState,
                                    appState: widget.appState,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: LiquidGlass(
                                      radius: GlassRadius.window,
                                      sigma: 6,
                                      floating: true,
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          SidePanel(
                                            tabsState: widget.tabsState,
                                          ),
                                          Expanded(
                                            child: Builder(
                                              builder: (context) {
                                                final tabs = widget.tabsState;
                                                if (!tabs.hasTabs) {
                                                  return HomeView(
                                                    appState: widget.appState,
                                                    tabsState: widget.tabsState,
                                                  );
                                                }
                                                return IndexedStack(
                                                  index: tabs.activeIndex,
                                                  children: [
                                                    for (var i = 0;
                                                        i < tabs.tabs.length;
                                                        i++)
                                                      DocumentView(
                                                        key: ValueKey(
                                                            '${tabs.tabs[i].path}-${tabs.tabs[i].reloadToken}'),
                                                        tab: tabs.tabs[i],
                                                        tabsState: tabs,
                                                        isActive:
                                                            i == tabs.activeIndex &&
                                                                !tabs.presentationMode,
                                                      ),
                                                  ],
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (_isDragOver)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: Container(
                              margin: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: GlassColors.electricBlue
                                    .withValues(alpha: 0.14),
                                borderRadius:
                                    BorderRadius.circular(GlassRadius.window),
                                border: Border.all(
                                  color: GlassColors.electricBlue
                                      .withValues(alpha: 0.80),
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: LiquidGlass(
                                  radius: GlassRadius.pill,
                                  floating: true,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 12),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(AppIcons.open,
                                          size: 18, color: p.textPrimary),
                                      const SizedBox(width: 10),
                                      Text(
                                        l10n.homeDropTitle,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: p.textPrimary,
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

                      if (widget.tabsState.presentationMode &&
                          widget.tabsState.active != null)
                        PresentationView(
                          tabsState: widget.tabsState,
                          onExit: _togglePresentation,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Map<ShortcutActivator, Intent> _shortcuts() {
    return const {
      SingleActivator(LogicalKeyboardKey.keyO, control: true):
          _OpenFileIntent(),
      SingleActivator(LogicalKeyboardKey.equal, control: true):
          _ZoomInIntent(),
      SingleActivator(LogicalKeyboardKey.numpadAdd, control: true):
          _ZoomInIntent(),
      SingleActivator(LogicalKeyboardKey.minus, control: true):
          _ZoomOutIntent(),
      SingleActivator(LogicalKeyboardKey.numpadSubtract, control: true):
          _ZoomOutIntent(),
      SingleActivator(LogicalKeyboardKey.digit0, control: true):
          _FitPageIntent(),
      SingleActivator(LogicalKeyboardKey.numpad0, control: true):
          _FitPageIntent(),
      SingleActivator(LogicalKeyboardKey.keyW, control: true):
          _CloseTabIntent(),
      SingleActivator(LogicalKeyboardKey.tab, control: true):
          _NextTabIntent(),
      SingleActivator(LogicalKeyboardKey.keyF, control: true):
          _SearchIntent(),
      SingleActivator(LogicalKeyboardKey.keyG, control: true):
          _GoToPageIntent(),
      SingleActivator(LogicalKeyboardKey.keyC, control: true):
          _CopyIntent(),
      SingleActivator(LogicalKeyboardKey.keyS, control: true):
          _SaveIntent(),
      SingleActivator(LogicalKeyboardKey.keyS, control: true, shift: true):
          _SaveCopyIntent(),
      SingleActivator(LogicalKeyboardKey.keyZ, control: true):
          _UndoIntent(),
      SingleActivator(LogicalKeyboardKey.keyY, control: true):
          _RedoIntent(),
      SingleActivator(LogicalKeyboardKey.f11): _PresentationIntent(),
      SingleActivator(LogicalKeyboardKey.escape): _EscapeIntent(),
      SingleActivator(LogicalKeyboardKey.keyP, control: true): _PrintIntent(),
    };
  }

  Map<Type, Action<Intent>> _actions() {
    return {
      _OpenFileIntent: CallbackAction<_OpenFileIntent>(
          onInvoke: (_) => HomeView.openFileDialog(context, widget.tabsState)),
      _ZoomInIntent: CallbackAction<_ZoomInIntent>(
          onInvoke: (_) => widget.tabsState.active?.zoomIn()),
      _ZoomOutIntent: CallbackAction<_ZoomOutIntent>(
          onInvoke: (_) => widget.tabsState.active?.zoomOut()),
      _FitPageIntent: CallbackAction<_FitPageIntent>(
          onInvoke: (_) => widget.tabsState.active?.fitPage()),
      _CloseTabIntent:
          CallbackAction<_CloseTabIntent>(onInvoke: (_) => _closeActiveTab()),
      _NextTabIntent: CallbackAction<_NextTabIntent>(
          onInvoke: (_) => widget.tabsState.cycleTab(1)),
      _SearchIntent: CallbackAction<_SearchIntent>(
          onInvoke: (_) => widget.tabsState.active?.toggleSearch()),
      _GoToPageIntent: CallbackAction<_GoToPageIntent>(
          onInvoke: (_) => _showGoToPage()),
      _CopyIntent:
          CallbackAction<_CopyIntent>(onInvoke: (_) => _copySelection()),
      _SaveIntent:
          CallbackAction<_SaveIntent>(onInvoke: (_) => _saveActive()),
      _SaveCopyIntent:
          CallbackAction<_SaveCopyIntent>(onInvoke: (_) => _saveCopyActive()),
      _UndoIntent: CallbackAction<_UndoIntent>(
          onInvoke: (_) => widget.tabsState.active?.editor.undo()),
      _RedoIntent: CallbackAction<_RedoIntent>(
          onInvoke: (_) => widget.tabsState.active?.editor.redo()),
      _PresentationIntent: CallbackAction<_PresentationIntent>(
          onInvoke: (_) => _togglePresentation()),
      _EscapeIntent:
          CallbackAction<_EscapeIntent>(onInvoke: (_) => _onEscape()),
      _PrintIntent: CallbackAction<_PrintIntent>(
          onInvoke: (_) => _printActive()),
    };
  }

  void _printActive() async {
    final tab = widget.tabsState.active;
    if (tab == null) return;
    try {
      await PrintService.printDocument(tab);
    } catch (_) {}
  }

  void _togglePresentation() async {
    final tabs = widget.tabsState;
    if (!tabs.hasTabs) return;
    final entering = !tabs.presentationMode;
    tabs.setPresentationMode(entering);
    await WindowService.setFullScreen(entering);
  }

  void _onEscape() {
    if (widget.tabsState.presentationMode) {
      _togglePresentation();
    }
  }

  void _saveActive() async {
    final tab = widget.tabsState.active;
    if (tab == null || !tab.editor.hasEdits || tab.editor.saving) return;
    final l10n = AppLocalizations.of(context)!;
    try {
      await SaveService.save(tab, l10n);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
        content: Text(friendlyError(e, l10n)),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  void _saveCopyActive() async {
    final tab = widget.tabsState.active;
    if (tab == null || tab.editor.saving) return;
    final l10n = AppLocalizations.of(context)!;
    try {
      await SaveService.saveCopy(tab, l10n);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
        content: Text(friendlyError(e, l10n)),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  void _showGoToPage() {
    final tab = widget.tabsState.active;
    if (tab == null || !tab.controller.isReady) return;
    showGoToPageDialog(context, tab);
  }

  void _copySelection() {
    final tab = widget.tabsState.active;
    if (tab == null || !tab.controller.isReady) return;
    final delegate = tab.controller.textSelectionDelegate;
    if (delegate.hasSelectedText) {
      delegate.copyTextSelection();
    }
  }

  void _closeActiveTab() async {
    final tabs = widget.tabsState;
    if (!tabs.hasTabs) {
      WindowService.close();
      return;
    }
    final index = tabs.activeIndex;
    final tab = tabs.requestClose(index);
    if (tab == null) return;
    final l10n = AppLocalizations.of(context)!;
    final save = await showUnsavedChangesDialog(context, tab.title, l10n);
    if (save == null) return;
    if (save) {
      try {
        await SaveService.save(tab, l10n);
      } catch (_) {
        return;
      }
    }
    final current = tabs.tabs.indexOf(tab);
    if (current != -1) tabs.forceClose(current);
  }
}

class _OpenFileIntent extends Intent {
  const _OpenFileIntent();
}

class _ZoomInIntent extends Intent {
  const _ZoomInIntent();
}

class _ZoomOutIntent extends Intent {
  const _ZoomOutIntent();
}

class _FitPageIntent extends Intent {
  const _FitPageIntent();
}

class _CloseTabIntent extends Intent {
  const _CloseTabIntent();
}

class _NextTabIntent extends Intent {
  const _NextTabIntent();
}

class _SearchIntent extends Intent {
  const _SearchIntent();
}

class _GoToPageIntent extends Intent {
  const _GoToPageIntent();
}

class _CopyIntent extends Intent {
  const _CopyIntent();
}

class _SaveIntent extends Intent {
  const _SaveIntent();
}

class _SaveCopyIntent extends Intent {
  const _SaveCopyIntent();
}

class _UndoIntent extends Intent {
  const _UndoIntent();
}

class _RedoIntent extends Intent {
  const _RedoIntent();
}

class _PresentationIntent extends Intent {
  const _PresentationIntent();
}

class _EscapeIntent extends Intent {
  const _EscapeIntent();
}

class _PrintIntent extends Intent {
  const _PrintIntent();
}

Future<bool?> showUnsavedChangesDialog(
  BuildContext context,
  String fileName,
  AppLocalizations l10n,
) {
  final p = GlassPalette.of(context);
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black45,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: Colors.transparent,
      contentPadding: EdgeInsets.zero,
      content: GlassPanel(
        floating: true,
        radius: GlassRadius.window,
        padding: const EdgeInsets.all(24),
        color: p.cardActive,
        child: SizedBox(
          width: 370,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.confirmCloseTitle,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.confirmCloseBody(fileName),
                style: TextStyle(
                  fontSize: 13,
                  color: p.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GhostButton(
                    label: l10n.commonCancel,
                    onPressed: () => Navigator.of(dialogContext).pop(null),
                  ),
                  const SizedBox(width: 8),
                  GhostButton(
                    label: l10n.confirmCloseDiscard,
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                  ),
                  const SizedBox(width: 8),
                  PrimaryButton(
                    label: l10n.confirmCloseSave,
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
