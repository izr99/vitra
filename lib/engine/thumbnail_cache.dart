import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:pdfrx/pdfrx.dart';

import '../storage/app_storage.dart';

/// Caché en disco de miniaturas para "Recientes".
///
/// En lugar de mantener hasta 24 documentos PDFium abiertos en memoria en la
/// pantalla de Inicio, renderiza la primera página en un PNG pequeño dentro de
/// `data/cache/thumbs/`, cierra inmediatamente el documento nativo y muestra la
/// miniatura ligera desde disco.
class RecentThumbnailCache {
  RecentThumbnailCache._();

  static final RecentThumbnailCache instance = RecentThumbnailCache._();

  static const int _maxCachedFiles = 36;
  static const double _maxThumbWidth = 240;
  static const double _maxThumbHeight = 320;

  Future<void> _serial = Future<void>.value();
  final Map<String, Future<File?>> _inflight = {};

  /// Devuelve el archivo PNG cacheado para [pdfPath], o `null` si el PDF no
  /// existe, tiene contraseña o falla al renderizar.
  Future<File?> getThumbnail(String pdfPath) {
    final normalized = File(pdfPath).absolute.path;
    return _inflight.putIfAbsent(normalized, () {
      final task = _enqueue(() => _loadOrRender(normalized));
      return task.whenComplete(() => _inflight.remove(normalized));
    });
  }

  Future<T> _enqueue<T>(Future<T> Function() fn) {
    final completer = Completer<T>();
    _serial = _serial.then((_) async {
      try {
        completer.complete(await fn());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  Future<File?> _loadOrRender(String pdfPath) async {
    final pdfFile = File(pdfPath);
    if (!pdfFile.existsSync()) return null;

    final FileStat stat;
    try {
      stat = await pdfFile.stat();
    } catch (_) {
      return null;
    }

    final thumbsDir = await AppStorage.instance.ensureSubDir('thumbs');
    final key =
        _fnv1aHex('$pdfPath|${stat.modified.millisecondsSinceEpoch}|${stat.size}');
    final outFile =
        File('${thumbsDir.path}${Platform.pathSeparator}$key.png');
    if (outFile.existsSync() && outFile.lengthSync() > 0) {
      return outFile;
    }

    PdfDocument? doc;
    ui.Image? image;
    try {
      await pdfrxFlutterInitialize();
      doc = await PdfDocument.openFile(
        pdfPath,
        firstAttemptByEmptyPassword: true,
        useProgressiveLoading: true,
      );
      if (doc.pages.isEmpty) return null;
      final page = doc.pages.first;
      if (page.width <= 0 || page.height <= 0) return null;

      final scale = math.min(
        _maxThumbWidth / page.width,
        _maxThumbHeight / page.height,
      );
      final targetW = math.max(1.0, (page.width * scale).roundToDouble());
      final targetH = math.max(1.0, (page.height * scale).roundToDouble());

      image = await page.renderForDisplay(
        fullWidth: targetW,
        fullHeight: targetH,
        backgroundColor: 0xFFFFFFFF,
        flags: PdfPageRenderFlags.limitedImageCache,
      );
      if (image == null) return null;

      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final tmp = File('${outFile.path}.tmp');
      await tmp.writeAsBytes(byteData.buffer.asUint8List(), flush: false);
      if (outFile.existsSync()) {
        try {
          await outFile.delete();
        } catch (_) {}
      }
      await tmp.rename(outFile.path);
      unawaited(_pruneOld(thumbsDir));
      return outFile;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('RecentThumbnailCache($pdfPath) failed: $e');
      }
      return null;
    } finally {
      image?.dispose();
      await doc?.dispose();
    }
  }

  Future<void> _pruneOld(Directory thumbsDir) async {
    try {
      final entries = thumbsDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.png'))
          .toList();
      if (entries.length <= _maxCachedFiles) return;
      entries.sort(
        (a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()),
      );
      final toDelete = entries.length - _maxCachedFiles;
      for (var i = 0; i < toDelete; i++) {
        try {
          entries[i].deleteSync();
        } catch (_) {}
      }
    } catch (_) {}
  }

  static String _fnv1aHex(String input) {
    var hash = 0xcbf29ce484222325;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(16, '0');
  }
}
