import 'dart:async';

/// Solicitudes de apertura de PDF (args CLI, segunda instancia, drag&drop).
///
/// Bufferiza los eventos emitidos antes de que exista oyente (main() emite
/// antes de runApp) para no perder el PDF de arranque.
class OpenRequests {
  OpenRequests._();

  static final _controller = StreamController<List<String>>.broadcast();
  static final List<List<String>> _pending = [];

  static Stream<List<String>> get stream => _controller.stream;

  /// Registra un oyente vaciando primero los eventos bufferizados.
  static StreamSubscription<List<String>> listen(
      void Function(List<String>) onData) {
    final StreamSubscription<List<String>> sub = _controller.stream.listen(onData);
    if (_pending.isNotEmpty) {
      final queued = List.of(_pending);
      _pending.clear();
      for (final args in queued) {
        onData(args);
      }
    }
    return sub;
  }

  static void emit(List<String> args) {
    final pdfs = pdfArgs(args);
    if (pdfs.isEmpty) return;
    if (_controller.hasListener) {
      _controller.add(pdfs);
    } else {
      _pending.add(pdfs);
    }
  }

  /// Filtra los argumentos que parecen rutas .pdf.
  static List<String> pdfArgs(List<String> args) => args
      .where((a) => a.toLowerCase().endsWith('.pdf') && !a.startsWith('-'))
      .toList();
}
