import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter/foundation.dart';

import '../engine/editor_ops.dart';

/// Herramientas de marcado y edición leve.
enum MarkupTool {
  none,
  highlight,
  underline,
  strike,
  eraser,
  freeText,
  ink,
  note,
  signature,
}

/// Colores del resaltador (amarillo, verde, rosa, azul).
const List<(String, int)> highlightColors = [
  ('yellow', 0xFFD100),
  ('green', 0x30D158),
  ('pink', 0xFF64C8),
  ('blue', 0x0A84FF),
];

/// Vista de una marca para pintar/interactuar en el overlay.
class MarkView {
  const MarkView({
    required this.id,
    required this.kind,
    required this.pageIndex,
    required this.rects,
    required this.color,
    this.opacity = 1,
    this.fromFile = false,
    this.points = const [],
    this.strokeWidth = 2,
    this.text,
    this.image,
  });

  final String id;
  final String kind; // OpKind.*
  final int pageIndex;
  final List<List<double>> rects;
  final int color;
  final double opacity;

  /// true = la marca ya existe en el archivo guardado.
  final bool fromFile;

  /// Puntos planos [x1,y1,x2,y2,...] (tinta pendiente).
  final List<double> points;
  final double strokeWidth;
  final String? text;
  final Uint8List? image;

  Rect bounds() {
    var l = double.infinity, b = double.infinity;
    var r = double.negativeInfinity, t = double.negativeInfinity;
    for (final rect in rects) {
      l = math.min(l, rect[0]);
      b = math.min(b, rect[1]);
      r = math.max(r, rect[2]);
      t = math.max(t, rect[3]);
    }
    return Rect.fromLTRB(l, b, r, t);
  }

  bool containsPoint(double x, double y, {double tol = 8.0}) {
    // Para trazos de tinta, comprobamos cercanía real a cada segmento.
    if (kind == OpKind.addInk && points.length >= 4) {
      final t2 = (tol + strokeWidth) * (tol + strokeWidth);
      for (var i = 0; i + 3 < points.length; i += 2) {
        if (_distSqToSegment(
                x, y, points[i], points[i + 1], points[i + 2], points[i + 3]) <=
            t2) {
          return true;
        }
      }
      return false;
    }
    for (final r in rects) {
      final minX = math.min(r[0], r[2]) - tol;
      final maxX = math.max(r[0], r[2]) + tol;
      final minY = math.min(r[1], r[3]) - tol;
      final maxY = math.max(r[1], r[3]) + tol;
      if (x >= minX && x <= maxX && y >= minY && y <= maxY) {
        return true;
      }
    }
    return false;
  }

  static double _distSqToSegment(
      double px, double py, double ax, double ay, double bx, double by) {
    final dx = bx - ax;
    final dy = by - ay;
    final lenSq = dx * dx + dy * dy;
    if (lenSq == 0) {
      final ex = px - ax;
      final ey = py - ay;
      return ex * ex + ey * ey;
    }
    final t = (((px - ax) * dx + (py - ay) * dy) / lenSq).clamp(0.0, 1.0);
    final projX = ax + t * dx;
    final projY = ay + t * dy;
    final ex = px - projX;
    final ey = py - projY;
    return ex * ex + ey * ey;
  }
}

/// Estado de edición de una pestaña: marcas visibles + pila de deshacer/rehacer
/// (lista real de operaciones pendientes de guardar).
class EditorState extends ChangeNotifier {
  EditorState({required this.tabPath});

  final String tabPath;

  /// Marcas tal como están en el archivo en disco.
  List<MarkView> _fileMarks = [];
  bool marksLoaded = false;
  bool saving = false;

  /// Operaciones pendientes de guardar, en orden de aplicación.
  final List<EditOpData> undoStack = [];
  final List<EditOpData> redoStack = [];

  MarkupTool tool = MarkupTool.none;
  int currentColor = highlightColors.first.$2;

  bool get hasEdits => undoStack.isNotEmpty || redoStack.isNotEmpty;

  /// Reconstruye las marcas visibles: archivo + ops pendientes.
  List<MarkView> get marks {
    final list = <MarkView>[];
    for (final m in _fileMarks) {
      list.add(m);
    }
    for (final op in undoStack) {
      switch (op.kind) {
        case OpKind.addHighlight:
        case OpKind.addUnderline:
        case OpKind.addStrikeOut:
        case OpKind.addFreeText:
        case OpKind.addInk:
        case OpKind.addNote:
        case OpKind.addImageStamp:
          list.add(MarkView(
            id: op.id!,
            kind: op.kind,
            pageIndex: op.pageIndex,
            rects: op.rects,
            color: op.color ?? 0xFFD100,
            opacity: op.opacity ?? 1,
            fromFile: false,
            points: op.points,
            strokeWidth: op.strokeWidth ?? 2,
            text: op.text,
            image: op.image,
          ));
        case OpKind.removeByName:
          list.removeWhere((m) => m.id == op.targetId);
        case OpKind.removeByRect:
          if (op.rects.isNotEmpty) {
            final target = op.rects.first;
            list.removeWhere((m) {
              if (m.pageIndex != op.pageIndex) return false;
              const tol = 2.0;
              final b = m.bounds();
              return (b.left - target[0]).abs() < tol &&
                  (b.bottom - target[1]).abs() < tol &&
                  (b.right - target[2]).abs() < tol &&
                  (b.top - target[3]).abs() < tol;
            });
          }
        case OpKind.fillText:
        case OpKind.fillCheck:
        case OpKind.fillRadio:
        case OpKind.fillChoice:
          // Los rellenos se reflejan en el overlay de formularios.
          break;
        case OpKind.rotatePage:
        case OpKind.removePage:
        case OpKind.movePage:
          break;
      }
    }
    return list;
  }

  /// Marcas del archivo en disco que fueron borradas en esta sesión (aún sin
  /// guardar), para tacharlas/ocultarlas visualmente de inmediato en el visor.
  List<MarkView> get removedFileMarks {
    final currentIds = marks.map((m) => m.id).toSet();
    return _fileMarks.where((m) => !currentIds.contains(m.id)).toList();
  }

  /// Valor actual de un campo de formulario (aplicando ops pendientes).
  String? formTextValue(String fieldName) {
    String? value;
    for (final op in undoStack) {
      if (op.fieldName == fieldName && op.kind == OpKind.fillText) {
        value = op.value;
      }
    }
    return value;
  }

  bool formChecked(String fieldName, bool initial) {
    var checked = initial;
    for (final op in undoStack) {
      if (op.fieldName == fieldName && op.kind == OpKind.fillCheck) {
        checked = op.checked ?? checked;
      }
    }
    return checked;
  }

  String? formChoiceValue(String fieldName, String? initial) {
    var value = initial;
    for (final op in undoStack) {
      if (op.fieldName == fieldName &&
          (op.kind == OpKind.fillChoice || op.kind == OpKind.fillRadio)) {
        value = op.value;
      }
    }
    return value;
  }

  /// Rellena un campo de formulario (op pendiente de guardar).
  void fillField(EditOpData op) {
    undoStack.add(op);
    redoStack.clear();
    notifyListeners();
  }

  /// Carga las marcas del archivo (al abrir o tras guardar).
  void setFileMarks(List<MarkExtract> extracts) {
    _fileMarks = extracts
        .map((e) => MarkView(
              id: e.id,
              kind: e.kind,
              pageIndex: e.pageIndex,
              rects: e.rects,
              color: e.color,
              opacity: e.opacity,
              fromFile: true,
            ))
        .toList();
    marksLoaded = true;
    notifyListeners();
  }

  void setTool(MarkupTool t) {
    if (tool == t) return;
    tool = t;
    notifyListeners();
  }

  void setColor(int color) {
    currentColor = color;
    notifyListeners();
  }

  /// Añade una marca nueva (op de adición).
  void addMark({
    required String kind,
    required int pageIndex,
    required List<List<double>> rects,
    int? color,
    double? strokeWidth,
    double? opacity,
    String? text,
    List<double> points = const [],
    Uint8List? image,
  }) {
    final id = 'app:${DateTime.now().microsecondsSinceEpoch}:'
        '${math.Random().nextInt(0x7FFFFFFF)}';
    undoStack.add(EditOpData(
      kind: kind,
      pageIndex: pageIndex,
      id: id,
      rects: rects,
      color: color,
      strokeWidth: strokeWidth,
      opacity: opacity,
      text: text,
      points: points,
      image: image,
    ));
    redoStack.clear();
    notifyListeners();
  }

  /// Elimina una marca visible (clic con borrador o menú contextual).
  void removeMark(MarkView mark) {
    if (!mark.fromFile) {
      // Marca creada en esta sesión: se quita su op de adición.
      final idx =
          undoStack.lastIndexWhere((op) => op.id == mark.id);
      if (idx != -1) {
        undoStack.removeAt(idx);
      }
      redoStack.clear();
      notifyListeners();
      return;
    }
    // Marca del archivo: op de eliminación.
    if (mark.id.startsWith('file:')) {
      final b = mark.bounds();
      undoStack.add(EditOpData(
        kind: OpKind.removeByRect,
        pageIndex: mark.pageIndex,
        rects: [
          [b.left, b.bottom, b.right, b.top]
        ],
      ));
    } else {
      undoStack.add(EditOpData(
        kind: OpKind.removeByName,
        pageIndex: mark.pageIndex,
        targetId: mark.id,
      ));
    }
    redoStack.clear();
    notifyListeners();
  }

  /// Deshace la última operación. Devuelve true si hubo algo que deshacer.
  bool undo() {
    if (undoStack.isEmpty) return false;
    final op = undoStack.removeLast();
    redoStack.add(op);
    notifyListeners();
    return true;
  }

  /// Rehace. Devuelve true si hubo algo que rehacer.
  bool redo() {
    if (redoStack.isEmpty) return false;
    final op = redoStack.removeLast();
    undoStack.add(op);
    notifyListeners();
    return true;
  }

  /// Tras guardar: limpia la pila (el archivo ya contiene las marcas).
  void clearAfterSave() {
    undoStack.clear();
    redoStack.clear();
    notifyListeners();
  }

  void setSaving(bool value) {
    if (saving == value) return;
    saving = value;
    notifyListeners();
  }
}
