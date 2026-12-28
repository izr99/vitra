import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:pdf_document/pdf_document.dart';

import 'editor_ops.dart';

/// Servicio de edición: TODAS las manipulaciones de bytes del PDF se ejecutan
/// dentro de `Isolate.run` para no bloquear el hilo de UI.
class PdfEditorService {
  PdfEditorService._();

  /// Extrae marcas y campos de formulario leyendo el archivo una sola vez
  /// dentro de un Isolate secundario (sin mantener los bytes en el Isolate UI).
  static Future<({List<MarkExtract> marks, List<FormExtractData> forms})>
      extractMarksAndFormsFromFile(String path) {
    return Isolate.run(() {
      try {
        final bytes = File(path).readAsBytesSync();
        final doc = PdfDocument.open(bytes);
        return (
          marks: _extractMarksFromDoc(doc),
          forms: _extractFormsFromDoc(doc),
        );
      } catch (_) {
        return (
          marks: const <MarkExtract>[],
          forms: const <FormExtractData>[],
        );
      }
    });
  }

  /// Extrae las marcas existentes de un archivo (para overlays).
  static Future<List<MarkExtract>> extractMarksFromFile(String path) async {
    return Isolate.run(() {
      try {
        final bytes = File(path).readAsBytesSync();
        return _extractMarks(bytes);
      } catch (_) {
        return const [];
      }
    });
  }

  static Future<List<MarkExtract>> extractMarksFromBytes(
      Uint8List bytes) async {
    return Isolate.run(() => _extractMarks(bytes));
  }

  static List<MarkExtract> _extractMarks(Uint8List bytes) {
    try {
      final doc = PdfDocument.open(bytes);
      return _extractMarksFromDoc(doc);
    } catch (_) {
      return const [];
    }
  }

  static List<MarkExtract> _extractMarksFromDoc(PdfDocument doc) {
    final result = <MarkExtract>[];
    try {
      final pageCount = doc.pageCount;
      for (var i = 0; i < pageCount; i++) {
        final page = doc.page(i);
        final annotations = page.annotations;
        for (final a in annotations) {
          final kind = kindFromSubtype(a.subtype);
          if (kind.isEmpty) continue;
          if (a.isHidden || !a.isPrint) continue;
          final rects = <List<double>>[
            [a.rect.left, a.rect.bottom, a.rect.right, a.rect.top]
          ];
          result.add(MarkExtract(
            pageIndex: i,
            kind: kind,
            id: a.name ?? _syntheticId(a),
            rects: rects,
            color: a.color ?? 0xFFD100,
            opacity: a.appearanceOpacity,
            text: a.contents,
          ));
        }
      }
    } catch (_) {
      // Documento ilegible: sin marcas.
    }
    return result;
  }

  static String _syntheticId(PdfAnnotation a) {
    final r = a.rect;
    return 'file:${a.subtype}:${r.left.toStringAsFixed(1)}:'
        '${r.bottom.toStringAsFixed(1)}:${r.right.toStringAsFixed(1)}:'
        '${r.top.toStringAsFixed(1)}';
  }

  /// Aplica operaciones y devuelve los bytes del PDF editado
  /// (actualización incremental sobre el original).
  static Future<Uint8List> applyEdits(
      Uint8List source, List<EditOpData> ops) {
    return Isolate.run(() => _applyEdits(source, ops));
  }

  static Uint8List _applyEdits(Uint8List source, List<EditOpData> ops) {
    final doc = PdfDocument.open(source);
    final editor = PdfEditor(doc);
    for (final op in ops) {
      _applyOp(editor, op);
    }
    return editor.save();
  }

  static void _applyOp(PdfEditor editor, EditOpData op) {
    switch (op.kind) {
      case OpKind.addHighlight:
      case OpKind.addUnderline:
      case OpKind.addStrikeOut:
        final quads = op.rects
            .map((r) => PdfRect(r[0], r[1], r[2], r[3]))
            .toList();
        if (quads.isEmpty) return;
        final color = op.color ?? 0xFFD100;
        if (op.kind == OpKind.addHighlight) {
          editor.addHighlight(op.pageIndex, quads,
              color: color, opacity: op.opacity ?? 1, name: op.id);
        } else if (op.kind == OpKind.addUnderline) {
          editor.addUnderline(op.pageIndex, quads,
              color: color, name: op.id);
        } else {
          editor.addStrikeOut(op.pageIndex, quads,
              color: color, name: op.id);
        }
        return;

      case OpKind.addFreeText:
        final r = op.rects.first;
        editor.addFreeText(
          op.pageIndex,
          PdfRect(r[0], r[1], r[2], r[3]),
          op.text ?? '',
          fontSize: op.strokeWidth ?? 12,
          color: op.color ?? 0x000000,
          name: op.id,
        );
        return;

      case OpKind.addInk:
        final strokes = <List<(double, double)>>[];
        // points: [x1,y1,x2,y2,...] un único trazo.
        final pts = <(double, double)>[];
        for (var i = 0; i + 1 < op.points.length; i += 2) {
          pts.add((op.points[i], op.points[i + 1]));
        }
        if (pts.isNotEmpty) strokes.add(pts);
        if (strokes.isEmpty) return;
        editor.addInk(
          op.pageIndex,
          strokes,
          color: op.color ?? 0xD02020,
          strokeWidth: op.strokeWidth ?? 2,
          opacity: op.opacity ?? 1,
          name: op.id,
        );
        return;

      case OpKind.addNote:
        editor.addNote(
          op.pageIndex,
          op.points.isNotEmpty ? op.points[0] : 72,
          op.points.length > 1 ? op.points[1] : 72,
          op.text ?? '',
          color: op.color ?? 0xFFD100,
          name: op.id,
        );
        return;

      case OpKind.addImageStamp:
        if (op.image == null || op.rects.isEmpty) return;
        final r = op.rects.first;
        editor.addImageStamp(
          op.pageIndex,
          PdfRect(r[0], r[1], r[2], r[3]),
          PdfEmbeddableImage.png(op.image!),
          name: op.id,
        );
        return;

      case OpKind.fillText:
        final field = _field(editor, op.fieldName);
        if (field != null) editor.setTextValue(field, op.value ?? '');
        return;

      case OpKind.fillCheck:
        final field = _field(editor, op.fieldName);
        if (field != null) editor.setCheckBoxValue(field, op.checked ?? false);
        return;

      case OpKind.fillRadio:
        final field = _field(editor, op.fieldName);
        if (field != null && op.value != null) {
          editor.setRadioValue(field, op.value!);
        }
        return;

      case OpKind.fillChoice:
        final field = _field(editor, op.fieldName);
        if (field != null && op.value != null) {
          editor.setChoiceValue(field, op.value!);
        }
        return;

      case OpKind.rotatePage:
        editor.rotatePage(op.pageIndex, op.argInt ?? 90);
        return;

      case OpKind.removePage:
        editor.removePage(op.pageIndex);
        return;

      case OpKind.movePage:
        editor.movePage(op.pageIndex, op.argInt ?? op.pageIndex);
        return;

      case OpKind.removeByName:
        if (op.targetId != null) {
          editor.removeAnnotationByName(op.targetId!);
        }
        return;

      case OpKind.removeByRect:
        if (op.rects.isEmpty) return;
        final r = op.rects.first;
        final page = editor.document.page(op.pageIndex);
        for (final a in page.annotations.toList()) {
          final ar = a.rect;
          const tol = 2.0;
          if ((ar.left - r[0]).abs() < tol &&
              (ar.bottom - r[1]).abs() < tol &&
              (ar.right - r[2]).abs() < tol &&
              (ar.top - r[3]).abs() < tol) {
            editor.removeAnnotation(op.pageIndex, a);
            return;
          }
        }
        return;
    }
  }

  static PdfFormField? _field(PdfEditor editor, String? name) {
    if (name == null) return null;
    final form = editor.acroForm;
    if (form == null) return null;
    return form.fieldNamed(name);
  }

  /// Extrae los campos AcroForm rellenables.
  static Future<List<FormExtractData>> extractForms(Uint8List bytes) {
    return Isolate.run(() => _extractForms(bytes));
  }

  static List<FormExtractData> _extractForms(Uint8List bytes) {
    try {
      final doc = PdfDocument.open(bytes);
      return _extractFormsFromDoc(doc);
    } catch (_) {
      return const [];
    }
  }

  static List<FormExtractData> _extractFormsFromDoc(PdfDocument doc) {
    final result = <FormExtractData>[];
    try {
      final form = PdfAcroForm.of(doc);
      if (form == null) return result;
      for (final field in form.fields) {
        final type = switch (field.type) {
          PdfFieldType.text => FormFieldType.text,
          PdfFieldType.checkBox => FormFieldType.checkbox,
          PdfFieldType.radioGroup => FormFieldType.radio,
          PdfFieldType.comboBox => FormFieldType.choice,
          PdfFieldType.listBox => FormFieldType.choice,
          _ => FormFieldType.other,
        };
        if (type == FormFieldType.other) continue;
        if (field.isReadOnly) continue;
        final widgets = <(int, List<double>)>[];
        for (var i = 0; i < field.widgets.length; i++) {
          final rect = field.widgetRect(i);
          final pageIdx = field.widgetPageIndex(i);
          if (rect == null || pageIdx < 0) continue;
          widgets.add((
            pageIdx,
            [rect.left, rect.bottom, rect.right, rect.top]
          ));
        }
        if (widgets.isEmpty) continue;
        result.add(FormExtractData(
          name: field.name,
          type: type,
          value: field.value,
          onStates: field.onStates,
          options: field.options,
          widgets: widgets,
        ));
      }
    } catch (_) {
      return result;
    }
    return result;
  }

  /// Verifica que los bytes sean un PDF legible (integridad post-guardado).
  static Future<bool> verifyBytes(Uint8List bytes) {
    return Isolate.run(() {
      try {
        final doc = PdfDocument.open(bytes);
        return doc.pageCount > 0;
      } catch (_) {
        return false;
      }
    });
  }
}
