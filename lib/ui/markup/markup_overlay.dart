import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/glass.dart';
import '../../engine/coordinates.dart';
import '../../engine/editor_ops.dart';
import '../../engine/signature_store.dart';
import '../../l10n/app_localizations.dart';
import '../../state/editor_state.dart';
import '../../state/tabs_state.dart';
import 'form_overlay.dart';
import 'signature_dialog.dart';

/// Registro de rects de página en pantalla (por número de página 1-based).
class PageRectRegistry {
  final Map<int, Rect> rects = {};

  void update(int pageNumber, Rect rect) {
    rects[pageNumber] = rect;
  }

  Rect? forPage(int pageNumber) => rects[pageNumber];
}

/// Construye el overlay de una página: marcas + firmas PNG + formularios +
/// lienzo interactivo cuando hay herramienta activa.
Widget buildPageOverlay(
  BuildContext context,
  Rect pageRect,
  PdfPage page, {
  required DocumentTab tab,
  required PageRectRegistry registry,
}) {
  registry.update(page.pageNumber, pageRect);
  final editor = tab.editor;
  final pageIndex = page.pageNumber - 1;
  return ListenableBuilder(
    listenable: Listenable.merge([editor, tab.formRevision]),
    builder: (context, _) {
      final pageMarks = editor.marks
          .where((m) => m.pageIndex == pageIndex && !m.fromFile)
          .toList();
      final removedFileMarks = editor.removedFileMarks
          .where((m) => m.pageIndex == pageIndex)
          .toList();
      final t = PageTransform.fromPage(page, pageRect);
      final imageStamps = pageMarks
          .where((m) =>
              m.kind == OpKind.addImageStamp &&
              m.image != null &&
              m.rects.isNotEmpty)
          .toList();

      return Stack(
        fit: StackFit.expand,
        children: [
          // Marcas vectoriales pendientes (resaltado, subrayado, tachado, tinta, texto, nota)
          // y máscara visual para marcas guardadas que fueron borradas en sesión.
          IgnorePointer(
            child: CustomPaint(
              size: pageRect.size,
              painter: MarksPainter(
                marks: pageMarks,
                removedFileMarks: removedFileMarks,
                pageRect: pageRect,
                page: page,
              ),
            ),
          ),

          // Vista previa real de firmas PNG recién insertadas.
          for (final stamp in imageStamps)
            Builder(
              builder: (_) {
                final local = t.pdfRectToLocal(stamp.rects.first);
                return Positioned(
                  left: local.left,
                  top: local.top,
                  width: local.width,
                  height: local.height,
                  child: IgnorePointer(
                    child: Image.memory(
                      stamp.image!,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    ),
                  ),
                );
              },
            ),

          // Formularios rellenables.
          Positioned.fill(
            child: FormOverlay(
              tab: tab,
              page: page,
              pageRect: pageRect,
            ),
          ),

          if (editor.tool != MarkupTool.none)
            MarkupCanvas(
              tab: tab,
              page: page,
              pageRect: pageRect,
            ),
        ],
      );
    },
  );
}

/// Pintor de marcas: resaltados, subrayados, tachados, texto, notas, tinta y
/// marcas de archivo pendientes de eliminación.
class MarksPainter extends CustomPainter {
  MarksPainter({
    required this.marks,
    required this.removedFileMarks,
    required this.pageRect,
    required this.page,
  });

  final List<MarkView> marks;
  final List<MarkView> removedFileMarks;
  final Rect pageRect;
  final PdfPage page;

  @override
  void paint(Canvas canvas, Size size) {
    if (marks.isEmpty && removedFileMarks.isEmpty) return;
    final t = PageTransform.fromPage(page, pageRect);

    // 1) Indicador visual limpio sobre marcas ya guardadas que el usuario borró
    //    (hasta que guarde el archivo, PDFium sigue mostrando la capa original).
    for (final removed in removedFileMarks) {
      for (final r in removed.rects) {
        final local = t.pdfRectToLocal(r).inflate(1.5);
        canvas.drawRRect(
          RRect.fromRectAndRadius(local, const Radius.circular(3)),
          Paint()..color = Colors.white.withValues(alpha: 0.72),
        );
        _paintOutlinedRect(
          canvas,
          local,
          const Color(0xFFFF5F56).withValues(alpha: 0.75),
          dashed: true,
        );
      }
    }

    // 2) Marcas nuevas de esta sesión.
    for (final mark in marks) {
      final color = Color(mark.color | 0xFF000000)
          .withValues(alpha: (mark.opacity.clamp(0.0, 1.0)) * 0.42);
      final full = Color(mark.color | 0xFF000000)
          .withValues(alpha: mark.opacity.clamp(0.0, 1.0));
      for (final r in mark.rects) {
        final local = t.pdfRectToLocal(r);
        switch (mark.kind) {
          case OpKind.addHighlight:
            canvas.drawRRect(
              RRect.fromRectAndRadius(local, const Radius.circular(2)),
              Paint()..color = color,
            );
            break;
          case OpKind.addUnderline:
            final line = Rect.fromLTRB(
              local.left,
              local.bottom - 2.4,
              local.right,
              local.bottom - 0.2,
            );
            canvas.drawRect(line, Paint()..color = full);
            break;
          case OpKind.addStrikeOut:
            final mid = (local.top + local.bottom) / 2;
            final line = Rect.fromLTRB(
              local.left,
              mid - 1.3,
              local.right,
              mid + 1.3,
            );
            canvas.drawRect(line, Paint()..color = full);
            break;
          case OpKind.addFreeText:
            _paintFreeText(canvas, local, full, mark);
            break;
          case OpKind.addNote:
            _paintNote(canvas, local, full);
            break;
          case OpKind.addInk:
            _paintInk(canvas, t, full, mark);
            break;
          case OpKind.addImageStamp:
            if (mark.image == null) {
              _paintOutlinedRect(canvas, local, full, dashed: true);
            }
            break;
          default:
            break;
        }
      }
    }
  }

  void _paintOutlinedRect(Canvas canvas, Rect rect, Color color,
      {bool dashed = false}) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color;
    if (dashed) {
      const dash = 4.0;
      var x = rect.left;
      while (x < rect.right) {
        canvas.drawLine(Offset(x, rect.top),
            Offset(math.min(x + dash, rect.right), rect.top), paint);
        canvas.drawLine(Offset(x, rect.bottom),
            Offset(math.min(x + dash, rect.right), rect.bottom), paint);
        x += dash * 2;
      }
      var y = rect.top;
      while (y < rect.bottom) {
        canvas.drawLine(Offset(rect.left, y),
            Offset(rect.left, math.min(y + dash, rect.bottom)), paint);
        canvas.drawLine(Offset(rect.right, y),
            Offset(rect.right, math.min(y + dash, rect.bottom)), paint);
        y += dash * 2;
      }
    } else {
      canvas.drawRect(rect.deflate(0.6), paint);
    }
  }

  void _paintNote(Canvas canvas, Rect rect, Color color) {
    final r = Rect.fromPoints(rect.topLeft, rect.topLeft + const Offset(20, 20));
    final path = Path()
      ..moveTo(r.left, r.top)
      ..lineTo(r.right - 5, r.top)
      ..lineTo(r.right, r.top + 5)
      ..lineTo(r.right, r.bottom)
      ..lineTo(r.left, r.bottom)
      ..close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.92));
    canvas.drawPath(
      Path()
        ..moveTo(r.right - 5, r.top)
        ..lineTo(r.right - 5, r.top + 5)
        ..lineTo(r.right, r.top + 5)
        ..close(),
      Paint()..color = Colors.black26,
    );
  }

  void _paintFreeText(
      Canvas canvas, Rect local, Color color, MarkView mark) {
    final bg = Paint()..color = color.withValues(alpha: 0.08);
    canvas.drawRRect(
      RRect.fromRectAndRadius(local, const Radius.circular(3)),
      bg,
    );
    _paintOutlinedRect(canvas, local, color.withValues(alpha: 0.65));
    final painter = TextPainter(
      text: TextSpan(
        text: mark.text ?? '',
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontFamily: 'KodeMono',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    painter.layout(maxWidth: math.max(12, local.width - 6));
    painter.paint(canvas, Offset(local.left + 3, local.top + 3));
  }

  void _paintInk(
      Canvas canvas, PageTransform t, Color color, MarkView mark) {
    if (mark.points.length < 4) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = (mark.strokeWidth * t.scale).clamp(1.5, 10.0)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final path = Path();
    for (var i = 0; i + 1 < mark.points.length; i += 2) {
      final p = t.pdfToLocal(math.Point(mark.points[i], mark.points[i + 1]));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant MarksPainter old) =>
      old.pageRect != pageRect ||
      old.page != page ||
      !identical(old.marks, marks) ||
      !identical(old.removedFileMarks, removedFileMarks) ||
      old.marks.length != marks.length ||
      old.removedFileMarks.length != removedFileMarks.length;
}

/// Lienzo interactivo de marcado (sobre la página cuando hay herramienta).
class MarkupCanvas extends StatefulWidget {
  const MarkupCanvas({
    super.key,
    required this.tab,
    required this.page,
    required this.pageRect,
  });

  final DocumentTab tab;
  final PdfPage page;
  final Rect pageRect;

  @override
  State<MarkupCanvas> createState() => _MarkupCanvasState();
}

class _MarkupCanvasState extends State<MarkupCanvas> {
  Offset? _dragStart;
  Rect? _dragRect;
  List<double> _inkPoints = [];
  final ValueNotifier<Rect?> _preview = ValueNotifier<Rect?>(null);
  final ValueNotifier<List<double>?> _inkPreview =
      ValueNotifier<List<double>?>(null);

  EditorState get editor => widget.tab.editor;

  @override
  void dispose() {
    _preview.dispose();
    _inkPreview.dispose();
    super.dispose();
  }

  bool _eraseAt(Offset localPos) {
    final t = PageTransform.fromPage(widget.page, widget.pageRect);
    final pdf = t.localToPdf(localPos);
    final pageIndex = widget.page.pageNumber - 1;
    final tol = (10.0 / (t.scale > 0 ? t.scale : 1.0)).clamp(6.0, 18.0);
    final marks = editor.marks
        .where((m) =>
            m.pageIndex == pageIndex &&
            (m.kind == OpKind.addHighlight ||
                m.kind == OpKind.addUnderline ||
                m.kind == OpKind.addStrikeOut ||
                m.kind == OpKind.addFreeText ||
                m.kind == OpKind.addNote ||
                m.kind == OpKind.addInk ||
                m.kind == OpKind.addImageStamp))
        .toList();
    for (final m in marks.reversed) {
      if (m.containsPoint(pdf.x, pdf.y, tol: tol)) {
        editor.removeMark(m);
        return true;
      }
    }
    return false;
  }

  void _onPanStart(DragStartDetails details) {
    final local = details.localPosition;
    if (editor.tool == MarkupTool.eraser) {
      _eraseAt(local);
      return;
    }
    if (editor.tool == MarkupTool.ink) {
      _inkPoints = [local.dx, local.dy];
      _inkPreview.value = List.of(_inkPoints);
      return;
    }
    _dragStart = local;
    _dragRect = Rect.fromPoints(local, local);
    _preview.value = _dragRect;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final local = details.localPosition;
    if (editor.tool == MarkupTool.eraser) {
      _eraseAt(local);
      return;
    }
    if (editor.tool == MarkupTool.ink) {
      final n = _inkPoints.length;
      if (n >= 2) {
        final dx = local.dx - _inkPoints[n - 2];
        final dy = local.dy - _inkPoints[n - 1];
        if (dx * dx + dy * dy < 2.2) return;
      }
      _inkPoints.addAll([local.dx, local.dy]);
      _inkPreview.value = List.of(_inkPoints);
      return;
    }
    if (_dragStart == null) return;
    _dragRect = Rect.fromPoints(_dragStart!, local);
    _preview.value = _dragRect;
  }

  void _onPanEnd(DragEndDetails details) async {
    if (editor.tool == MarkupTool.eraser) return;

    if (editor.tool == MarkupTool.ink) {
      final pts = List<double>.of(_inkPoints);
      _inkPoints = [];
      _inkPreview.value = null;
      if (pts.length < 4) return;
      final t = PageTransform.fromPage(widget.page, widget.pageRect);
      final pdfPoints = <double>[];
      for (var i = 0; i + 1 < pts.length; i += 2) {
        final p = t.localToPdf(Offset(pts[i], pts[i + 1]));
        pdfPoints.addAll([p.x, p.y]);
      }
      var minX = double.infinity, minY = double.infinity;
      var maxX = double.negativeInfinity, maxY = double.negativeInfinity;
      for (var i = 0; i + 1 < pdfPoints.length; i += 2) {
        minX = math.min(minX, pdfPoints[i]);
        maxX = math.max(maxX, pdfPoints[i]);
        minY = math.min(minY, pdfPoints[i + 1]);
        maxY = math.max(maxY, pdfPoints[i + 1]);
      }
      editor.addMark(
        kind: OpKind.addInk,
        pageIndex: widget.page.pageNumber - 1,
        rects: [
          [minX - 2, minY - 2, maxX + 2, maxY + 2]
        ],
        color: editor.currentColor,
        strokeWidth: 2.2,
        points: pdfPoints,
      );
      return;
    }

    var rect = _dragRect;
    _dragStart = null;
    _dragRect = null;
    _preview.value = null;
    if (rect == null) return;
    if (rect.width < 4) return;

    // Si el usuario arrastra una línea horizontal fina (resaltar/subrayar/tachar),
    // garantizamos una altura mínima legible alrededor del trazo.
    const minBandHeight = 14.0;
    if (rect.height < minBandHeight) {
      final cy = rect.center.dy;
      rect = Rect.fromLTRB(
        rect.left,
        (cy - minBandHeight / 2).clamp(0.0, widget.pageRect.height),
        rect.right,
        (cy + minBandHeight / 2).clamp(0.0, widget.pageRect.height),
      );
    }

    final t = PageTransform.fromPage(widget.page, widget.pageRect);
    final pdfRect = t.localRectToPdfRect(rect, widget.pageRect);
    final pageIndex = widget.page.pageNumber - 1;
    switch (editor.tool) {
      case MarkupTool.highlight:
        editor.addMark(
          kind: OpKind.addHighlight,
          pageIndex: pageIndex,
          rects: [pdfRect],
          color: editor.currentColor,
        );
        break;
      case MarkupTool.underline:
        editor.addMark(
          kind: OpKind.addUnderline,
          pageIndex: pageIndex,
          rects: [pdfRect],
          color: editor.currentColor,
        );
        break;
      case MarkupTool.strike:
        editor.addMark(
          kind: OpKind.addStrikeOut,
          pageIndex: pageIndex,
          rects: [pdfRect],
          color: editor.currentColor,
        );
        break;
      default:
        break;
    }
  }

  void _onTapUp(TapUpDetails details) async {
    final editor = widget.tab.editor;
    final tool = editor.tool;
    final t = PageTransform.fromPage(widget.page, widget.pageRect);
    final pdf = t.localToPdf(details.localPosition);
    final pageIndex = widget.page.pageNumber - 1;

    if (tool == MarkupTool.eraser) {
      _eraseAt(details.localPosition);
      return;
    }

    if (tool == MarkupTool.freeText) {
      final text = await showFreeTextDialog(context);
      if (text == null || text.trim().isEmpty) return;
      const boxW = 200.0;
      const boxH = 44.0;
      final l = (pdf.x - boxW / 2)
          .clamp(0.0, math.max(0.0, t.pageWidth - boxW))
          .toDouble();
      final top = (pdf.y + boxH / 2).clamp(boxH, t.pageHeight).toDouble();
      editor.addMark(
        kind: OpKind.addFreeText,
        pageIndex: pageIndex,
        rects: [
          [l, top - boxH, l + boxW, top]
        ],
        color: editor.currentColor,
        strokeWidth: 12,
        text: text.trim(),
      );
      editor.setTool(MarkupTool.none);
      return;
    }

    if (tool == MarkupTool.note) {
      final l10n = AppLocalizations.of(context)!;
      final noteText = await showFreeTextDialog(
        context,
        title: l10n.editNote,
        hint: l10n.notePlaceholder,
      );
      if (noteText == null) return;
      editor.addMark(
        kind: OpKind.addNote,
        pageIndex: pageIndex,
        rects: [
          [pdf.x, pdf.y - 20, pdf.x + 20, pdf.y]
        ],
        points: [pdf.x, pdf.y],
        color: editor.currentColor,
        text: noteText.trim(),
      );
      editor.setTool(MarkupTool.none);
      return;
    }

    if (tool == MarkupTool.signature) {
      var data = await SignatureStore.instance.load();
      if (data == null) {
        if (!mounted) return;
        final drew = await showSignatureDialog(context);
        if (drew == null || drew.isEmpty) return;
        await SignatureStore.instance.save(drew);
        data = drew;
      }
      const stampW = 160.0;
      final aspect = await SignatureStore.instance.aspectRatio();
      final stampH = (stampW / (aspect <= 0 ? 3 : aspect))
          .clamp(24.0, t.pageHeight)
          .toDouble();
      final l = (pdf.x - stampW / 2)
          .clamp(0.0, math.max(0.0, t.pageWidth - stampW))
          .toDouble();
      final bottom = (pdf.y - stampH / 2)
          .clamp(0.0, math.max(0.0, t.pageHeight - stampH))
          .toDouble();
      editor.addMark(
        kind: OpKind.addImageStamp,
        pageIndex: pageIndex,
        rects: [
          [l, bottom, l + stampW, bottom + stampH]
        ],
        image: data,
      );
      editor.setTool(MarkupTool.none);
      return;
    }
  }

  void _onSecondaryTapUp(TapUpDetails details) async {
    final t = PageTransform.fromPage(widget.page, widget.pageRect);
    final pdf = t.localToPdf(details.localPosition);
    final tol = (10.0 / (t.scale > 0 ? t.scale : 1.0)).clamp(6.0, 18.0);
    final marks = widget.tab.editor.marks
        .where((m) =>
            m.pageIndex == widget.page.pageNumber - 1 &&
            (m.kind == OpKind.addHighlight ||
                m.kind == OpKind.addUnderline ||
                m.kind == OpKind.addStrikeOut ||
                m.kind == OpKind.addFreeText ||
                m.kind == OpKind.addNote ||
                m.kind == OpKind.addInk ||
                m.kind == OpKind.addImageStamp))
        .toList();
    MarkView? target;
    for (final m in marks.reversed) {
      if (m.containsPoint(pdf.x, pdf.y, tol: tol)) {
        target = m;
        break;
      }
    }
    if (target == null) return;
    final l10n = AppLocalizations.of(context)!;
    await GlassContextMenu.show(
      context: context,
      position: details.globalPosition,
      actions: [
        (
          AppIcons.trash,
          l10n.markupErase,
          () => widget.tab.editor.removeMark(target!),
        ),
      ],
    );
  }

  MouseCursor _cursorFor(MarkupTool tool) => switch (tool) {
        MarkupTool.highlight ||
        MarkupTool.underline ||
        MarkupTool.strike ||
        MarkupTool.ink =>
          SystemMouseCursors.precise,
        MarkupTool.eraser => SystemMouseCursors.cell,
        MarkupTool.freeText => SystemMouseCursors.text,
        MarkupTool.note || MarkupTool.signature => SystemMouseCursors.click,
        MarkupTool.none => SystemMouseCursors.basic,
      };

  @override
  Widget build(BuildContext context) {
    final isTapOnly = editor.tool == MarkupTool.freeText ||
        editor.tool == MarkupTool.note ||
        editor.tool == MarkupTool.signature;
    return MouseRegion(
      cursor: _cursorFor(editor.tool),
      child: Stack(
        children: [
          Positioned.fill(
            child: ValueListenableBuilder<Rect?>(
              valueListenable: _preview,
              builder: (context, rect, _) {
                if (rect == null) return const SizedBox.shrink();
                return IgnorePointer(
                  child: CustomPaint(
                    size: widget.pageRect.size,
                    painter: _DragPreviewPainter(
                      rect: rect,
                      tool: editor.tool,
                      color: editor.currentColor,
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned.fill(
            child: ValueListenableBuilder<List<double>?>(
              valueListenable: _inkPreview,
              builder: (context, points, _) {
                if (points == null) return const SizedBox.shrink();
                return IgnorePointer(
                  child: CustomPaint(
                    size: widget.pageRect.size,
                    painter: _InkPreviewPainter(
                      points: points,
                      color: editor.currentColor,
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: isTapOnly ? null : _onPanStart,
              onPanUpdate: isTapOnly ? null : _onPanUpdate,
              onPanEnd: isTapOnly ? null : _onPanEnd,
              onTapUp: _onTapUp,
              onSecondaryTapUp: _onSecondaryTapUp,
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Vista previa del rect mientras se arrastra.
class _DragPreviewPainter extends CustomPainter {
  _DragPreviewPainter({
    required this.rect,
    required this.tool,
    required this.color,
  });

  final Rect rect;
  final MarkupTool tool;
  final int color;

  @override
  void paint(Canvas canvas, Size size) {
    final base = Color(color | 0xFF000000);
    var visual = rect;
    const minBand = 14.0;
    if (visual.height < minBand) {
      final cy = visual.center.dy;
      visual = Rect.fromLTRB(
        visual.left,
        cy - minBand / 2,
        visual.right,
        cy + minBand / 2,
      );
    }
    switch (tool) {
      case MarkupTool.highlight:
        canvas.drawRRect(
          RRect.fromRectAndRadius(visual, const Radius.circular(2)),
          Paint()..color = base.withValues(alpha: 0.38),
        );
        break;
      case MarkupTool.underline:
        canvas.drawRect(
          Rect.fromLTRB(
              visual.left, visual.bottom - 2.6, visual.right, visual.bottom),
          Paint()..color = base,
        );
        break;
      case MarkupTool.strike:
        final mid = (visual.top + visual.bottom) / 2;
        canvas.drawRect(
          Rect.fromLTRB(visual.left, mid - 1.3, visual.right, mid + 1.3),
          Paint()..color = base,
        );
        break;
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _DragPreviewPainter old) =>
      old.rect != rect || old.color != color || old.tool != tool;
}

/// Vista previa del trazo de tinta en vivo.
class _InkPreviewPainter extends CustomPainter {
  _InkPreviewPainter({required this.points, required this.color});

  final List<double> points;
  final int color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 4) return;
    final paint = Paint()
      ..color = Color(color | 0xFF000000)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final path = Path();
    for (var i = 0; i + 1 < points.length; i += 2) {
      if (i == 0) {
        path.moveTo(points[0], points[1]);
      } else {
        path.lineTo(points[i], points[i + 1]);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _InkPreviewPainter old) => true;
}

/// Clic sobre una marca (sin herramienta activa) -> menú contextual.
Future<void> showMarkContextMenu(
  BuildContext viewerContext,
  DocumentTab tab,
  PageRectRegistry registry,
  Offset localPosition,
) async {
  final controller = tab.controller;
  final hit = controller.getPdfPageHitTestResult(
    localPosition,
    useDocumentLayoutCoordinates: false,
  );
  if (hit == null) return;
  final pageRect = registry.forPage(hit.page.pageNumber);
  if (pageRect == null) return;
  final t = PageTransform.fromPage(hit.page, pageRect);
  final pdf = t.localToPdf(localPosition - pageRect.topLeft);
  final tol = (10.0 / (t.scale > 0 ? t.scale : 1.0)).clamp(6.0, 18.0);
  final marks = tab.editor.marks
      .where((m) =>
          m.pageIndex == hit.page.pageNumber - 1 &&
          (m.kind == OpKind.addHighlight ||
              m.kind == OpKind.addUnderline ||
              m.kind == OpKind.addStrikeOut ||
              m.kind == OpKind.addFreeText ||
              m.kind == OpKind.addNote ||
              m.kind == OpKind.addInk ||
              m.kind == OpKind.addImageStamp))
      .toList();
  MarkView? target;
  for (final m in marks.reversed) {
    if (m.containsPoint(pdf.x, pdf.y, tol: tol)) {
      target = m;
      break;
    }
  }
  if (target == null) return;
  final l10n = AppLocalizations.of(viewerContext)!;
  final box = viewerContext.findRenderObject() as RenderBox?;
  final global = box?.localToGlobal(localPosition) ?? Offset.zero;
  await GlassContextMenu.show(
    context: viewerContext,
    position: global,
    actions: [
      (
        AppIcons.trash,
        l10n.markupErase,
        () => tab.editor.removeMark(target!),
      ),
    ],
  );
}
