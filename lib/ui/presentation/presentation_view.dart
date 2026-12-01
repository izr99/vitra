import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../l10n/app_localizations.dart';
import '../../state/tabs_state.dart';

/// Modo presentación: pantalla completa real, fondo negro puro, página
/// centrada, navegación por teclado (flechas, RePág/AvPág, Espacio, Inicio/Fin),
/// rueda del ratón y clic, con cursor que se oculta automáticamente.
class PresentationView extends StatefulWidget {
  const PresentationView({
    super.key,
    required this.tabsState,
    required this.onExit,
  });

  final TabsState tabsState;
  final VoidCallback onExit;

  @override
  State<PresentationView> createState() => _PresentationViewState();
}

class _PresentationViewState extends State<PresentationView> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'PresentationView');
  late int _page;
  Timer? _hideTimer;
  bool _cursorHidden = false;
  bool _indicatorVisible = true;
  DateTime _lastWheel = DateTime.fromMillisecondsSinceEpoch(0);

  DocumentTab get tab => widget.tabsState.active!;

  @override
  void initState() {
    super.initState();
    _page = tab.currentPage;
    HardwareKeyboard.instance.addHandler(_handleHardwareKey);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
    _scheduleHide();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleHardwareKey);
    _focusNode.dispose();
    _hideTimer?.cancel();
    super.dispose();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _cursorHidden = true;
        _indicatorVisible = false;
      });
    });
  }

  void _wake() {
    if (_cursorHidden || !_indicatorVisible) {
      setState(() {
        _cursorHidden = false;
        _indicatorVisible = true;
      });
    }
    _scheduleHide();
  }

  void _go(int page) {
    if (page < 1 || (tab.pageCount > 0 && page > tab.pageCount)) return;
    setState(() => _page = page);
    tab.setPage(page);
    _wake();
  }

  void _next() => _go(_page + 1);
  void _prev() => _go(_page - 1);

  /// Captura global de teclado mientras el modo presentación está abierto
  /// para que las flechas funcionen siempre aunque otro widget tuviera foco.
  bool _handleHardwareKey(KeyEvent event) {
    if (!mounted) return false;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;
    final key = event.logicalKey;
    switch (key) {
      case LogicalKeyboardKey.escape:
      case LogicalKeyboardKey.f11:
        widget.onExit();
        return true;
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.arrowDown:
      case LogicalKeyboardKey.space:
      case LogicalKeyboardKey.pageDown:
      case LogicalKeyboardKey.enter:
        _next();
        return true;
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.arrowUp:
      case LogicalKeyboardKey.pageUp:
      case LogicalKeyboardKey.backspace:
        _prev();
        return true;
      case LogicalKeyboardKey.home:
        _go(1);
        return true;
      case LogicalKeyboardKey.end:
        _go(tab.pageCount);
        return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      child: Listener(
        onPointerSignal: (event) {
          if (event is PointerScrollEvent) {
            final now = DateTime.now();
            if (now.difference(_lastWheel).inMilliseconds < 180) return;
            _lastWheel = now;
            if (event.scrollDelta.dy > 0) {
              _next();
            } else if (event.scrollDelta.dy < 0) {
              _prev();
            }
          }
        },
        child: MouseRegion(
          cursor:
              _cursorHidden ? SystemMouseCursors.none : MouseCursor.defer,
          onHover: (_) => _wake(),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) {
              final width = MediaQuery.sizeOf(context).width;
              if (details.globalPosition.dx > width / 2) {
                _next();
              } else {
                _prev();
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              color: const Color(0xFF000000),
              child: Stack(
                children: [
                  Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: child,
                      ),
                      child: KeyedSubtree(
                        key: ValueKey('pres-$_page'),
                        child: PdfDocumentViewBuilder(
                          documentRef: tab.docRef,
                          builder: (context, document) {
                            if (document == null) {
                              return const SizedBox.shrink();
                            }
                            return PdfPageView(
                              document: document,
                              pageNumber: _page,
                              alignment: Alignment.center,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 28,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: _indicatorVisible ? 1 : 0,
                        duration: const Duration(milliseconds: 350),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xCC101015),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              l10n.pageIndicator(_page, tab.pageCount),
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFFF1F0E1),
                                fontFeatures: [FontFeature.tabularFigures()],
                                fontFamily: 'KodeMono',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 18,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: _indicatorVisible ? 0.7 : 0,
                        duration: const Duration(milliseconds: 350),
                        child: Center(
                          child: Text(
                            l10n.presentationExitHint,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.55),
                              fontFamily: 'KodeMono',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
