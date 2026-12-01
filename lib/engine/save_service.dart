import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../l10n/app_localizations.dart';
import '../platform/password_provider.dart';
import '../state/app_state.dart';
import '../state/tabs_state.dart';
import 'editor_ops.dart';
import 'pdf_editor_service.dart';

/// Guardado seguro: escritura atómica (.tmp -> verificar -> reemplazar) y
/// copia "Guardar como". Todas las operaciones de bytes corren en Isolate.
class SaveService {
  SaveService._();

  /// Guarda dentro del mismo PDF. Lanza [SaveException] en fallo.
  /// [extraOps]: operaciones adicionales (p. ej. ops de página) que se
  /// aplican en la misma revisión, después de las marcas pendientes.
  static Future<void> save(
      DocumentTab tab, AppLocalizations l10n,
      {List<EditOpData> extraOps = const []}) async {
    final editor = tab.editor;
    if (editor.saving) return;
    if (!editor.hasEdits && extraOps.isEmpty) return;

    final file = File(tab.path);
    if (!file.existsSync()) {
      throw SaveException(PdfErrorKind.notFound);
    }

    editor.setSaving(true);
    File? tmp;
    try {
      final source = await file.readAsBytes();
      final ops = List<EditOpData>.of(editor.undoStack)..addAll(extraOps);
      Uint8List result;
      try {
        result = await PdfEditorService.applyEdits(source, ops);
      } catch (e) {
        throw SaveException(classifyError(e));
      }

      // Verificación de integridad antes de tocar el original.
      final ok = await PdfEditorService.verifyBytes(result);
      if (!ok) throw SaveException(PdfErrorKind.damaged);

      // Escritura atómica: .tmp en el mismo directorio, luego reemplazo.
      tmp = File('${tab.path}.tmp');
      await tmp.writeAsBytes(result, flush: true);
      try {
        if (file.existsSync()) await file.delete();
      } catch (_) {}
      try {
        await tmp.rename(tab.path);
      } on FileSystemException {
        // Último recurso: copiar y borrar el temporal.
        await tmp.copy(tab.path);
        if (tmp.existsSync()) {
          try {
            await tmp.delete();
          } catch (_) {}
        }
      }
      tmp = null;

      editor.clearAfterSave();
      tab.setDirty(false);
      // Recarga el visor para renderizar las anotaciones reales.
      tab.reload(page: tab.currentPage);
      // Recarga marcas y formularios del archivo actualizado.
      await loadMarksForTab(tab);
    } finally {
      if (tmp != null && tmp.existsSync()) {
        try {
          await tmp.delete();
        } catch (_) {}
      }
      editor.setSaving(false);
    }
  }

  /// Aplica una operación de página (rotar/eliminar/mover) guardando
  /// inmediatamente en el archivo junto con las marcas pendientes.
  static Future<void> applyPageOp(
    DocumentTab tab,
    EditOpData op,
    AppLocalizations l10n,
  ) async {
    await save(tab, l10n, extraOps: [op]);
  }

  /// Ctrl+Shift+S: guarda una copia (con las marcas aplicadas) donde el
  /// usuario elija. Devuelve true si se guardó.
  static Future<bool> saveCopy(
      DocumentTab tab, AppLocalizations l10n) async {
    try {
      final file = File(tab.path);
      if (!file.existsSync()) throw SaveException(PdfErrorKind.notFound);
      final source = await file.readAsBytes();
      final result = tab.editor.hasEdits
          ? await PdfEditorService.applyEdits(
              source, List<EditOpData>.of(tab.editor.undoStack))
          : source;
      final uri = await FilePicker.saveFile(
        fileName: tab.title,
        bytes: result,
        mimeType: 'application/pdf',
      );
      return uri != null;
    } on SaveException {
      rethrow;
    } catch (e) {
      throw SaveException(classifyError(e));
    }
  }
}

/// Error de guardado con clasificación amable.
class SaveException implements Exception {
  const SaveException(this.kind);

  final PdfErrorKind kind;

  String message(AppLocalizations l10n) => switch (kind) {
        PdfErrorKind.notFound => l10n.errorFileNotFound,
        PdfErrorKind.password => l10n.errorPasswordMessage,
        PdfErrorKind.damaged => l10n.errorSaveFailed,
        PdfErrorKind.writeFailed => l10n.errorWriteFailed,
        PdfErrorKind.unknown => l10n.errorSaveFailed,
      };
}

/// Mensaje de error traducido para un error genérico.
String friendlyError(Object error, AppLocalizations l10n) {
  if (error is SaveException) return error.message(l10n);
  final s = error.toString().toLowerCase();
  if (s.contains('password')) return l10n.errorPasswordMessage;
  if (s.contains('no such file') || s.contains('not found')) {
    return l10n.errorFileNotFound;
  }
  return l10n.errorOpenFailed;
}

/// Extrae y carga las marcas + formularios del archivo en el estado.
Future<void> loadMarksForTab(DocumentTab tab) async {
  try {
    final marks = await PdfEditorService.extractMarksFromFile(tab.path);
    tab.editor.setFileMarks(marks);
  } catch (e) {
    if (kDebugMode) debugPrint('loadMarksForTab failed: $e');
    tab.editor.setFileMarks(const []);
  }
  try {
    final bytes = await File(tab.path).readAsBytes();
    final fields = await PdfEditorService.extractForms(bytes);
    tab.formFields = fields;
    tab.notifyListeners();
  } catch (e) {
    if (kDebugMode) debugPrint('extractForms failed: $e');
    tab.formFields = [];
  }
}
