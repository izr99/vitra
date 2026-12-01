import 'dart:typed_data';

/// Tipos de operación de edición soportados por el motor (pdf_document).
class OpKind {
  OpKind._();

  // Marcado (fase 3)
  static const addHighlight = 'addHighlight';
  static const addUnderline = 'addUnderline';
  static const addStrikeOut = 'addStrikeOut';

  // Edición leve (fase 5)
  static const addFreeText = 'addFreeText';
  static const addInk = 'addInk';
  static const addNote = 'addNote';
  static const addImageStamp = 'addImageStamp';

  // Formularios (fase 5)
  static const fillText = 'fillText';
  static const fillCheck = 'fillCheck';
  static const fillRadio = 'fillRadio';
  static const fillChoice = 'fillChoice';

  // Páginas (fase 5)
  static const rotatePage = 'rotatePage';
  static const removePage = 'removePage';
  static const movePage = 'movePage';

  // Borrado
  static const removeByName = 'removeByName';
  static const removeByRect = 'removeByRect';
}

/// Operación de edición serializable (enviable a un Isolate).
///
/// Todas las coordenadas de `rects` están en espacio PDF de página:
/// [left, bottom, right, top], origen abajo-izquierda.
class EditOpData {
  const EditOpData({
    required this.kind,
    this.pageIndex = 0,
    this.id,
    this.targetId,
    this.rects = const [],
    this.color,
    this.strokeWidth,
    this.opacity,
    this.text,
    this.argInt,
    this.points = const [],
    this.image,
    this.fieldName,
    this.value,
    this.checked,
  });

  final String kind;
  final int pageIndex;

  /// Nombre único (/NM) para marcas nuevas.
  final String? id;

  /// Nombre de la marca a eliminar (para removeByName).
  final String? targetId;

  final List<List<double>> rects;
  final int? color; // 0xRRGGBB
  final double? strokeWidth;
  final double? opacity;
  final String? text;
  final int? argInt;

  /// Puntos planos [x1,y1,x2,y2,...] para tinta.
  final List<double> points;

  /// PNG para sellos/firmas.
  final Uint8List? image;

  final String? fieldName;
  final String? value;
  final bool? checked;
}

/// Marca extraída de un PDF existente (para previsualización e interacción).
class MarkExtract {
  const MarkExtract({
    required this.pageIndex,
    required this.kind,
    required this.id,
    required this.rects,
    this.color = 0xFFD100,
    this.opacity = 1,
    this.text,
  });

  final int pageIndex;
  final String kind; // OpKind.*
  final String id; // /NM o id sintético 'file:<hash>'
  final List<List<double>> rects;
  final int color;
  final double opacity;
  final String? text;
}

/// Subtipo de anotación PDF -> OpKind de la app.
String kindFromSubtype(String subtype) {
  switch (subtype) {
    case 'Highlight':
      return OpKind.addHighlight;
    case 'Underline':
      return OpKind.addUnderline;
    case 'StrikeOut':
      return OpKind.addStrikeOut;
    case 'FreeText':
      return OpKind.addFreeText;
    case 'Ink':
      return OpKind.addInk;
    case 'Text':
      return OpKind.addNote;
    case 'Stamp':
      return OpKind.addImageStamp;
    default:
      return '';
  }
}

/// Tipos de campo AcroForm que la app sabe rellenar.
enum FormFieldType { text, checkbox, radio, choice, other }

/// Campo de formulario extraído (para overlays rellenables).
class FormExtractData {
  const FormExtractData({
    required this.name,
    required this.type,
    required this.value,
    required this.onStates,
    required this.options,
    required this.widgets,
  });

  final String name;
  final FormFieldType type;
  final String? value;
  final List<String> onStates;

  /// Opciones (export, display) para combo/lista.
  final List<(String, String)> options;

  /// Widgets: (pageIndex, [l, b, r, t]).
  final List<(int, List<double>)> widgets;
}

/// Clasificación de errores amable para la UI.
enum PdfErrorKind { damaged, password, notFound, writeFailed, unknown }

PdfErrorKind classifyError(Object error) {
  final s = error.toString().toLowerCase();
  if (s.contains('password')) return PdfErrorKind.password;
  if (s.contains('format') || s.contains('damaged') || s.contains('header')) {
    return PdfErrorKind.damaged;
  }
  if (s.contains('no such file') || s.contains('not found')) {
    return PdfErrorKind.notFound;
  }
  return PdfErrorKind.unknown;
}
