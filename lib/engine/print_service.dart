import 'dart:io';
import 'dart:typed_data';

import 'package:printing/printing.dart';

import '../engine/editor_ops.dart';
import '../engine/pdf_editor_service.dart';
import '../state/tabs_state.dart';

/// Impresión nativa con las marcas/ediciones aplicadas.
class PrintService {
  PrintService._();

  /// Imprime el documento actual (con ediciones pendientes aplicadas).
  static Future<bool> printDocument(DocumentTab tab) async {
    if (!tab.controller.isReady) return false;
    final file = File(tab.path);
    if (!file.existsSync()) return false;
    final source = await file.readAsBytes();
    Uint8List bytes = source;
    if (tab.editor.hasEdits) {
      bytes = await PdfEditorService.applyEdits(
        source,
        List<EditOpData>.of(tab.editor.undoStack),
      );
    }
    return Printing.layoutPdf(
      onLayout: (format) async => bytes,
      name: tab.title,
      usePrinterSettings: true,
    );
  }
}
