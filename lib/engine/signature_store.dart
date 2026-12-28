import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui show ImageByteFormat, PictureRecorder;

import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;

import '../../storage/app_storage.dart';

/// Almacén de la firma dibujada (PNG reutilizable, en AppStorage).
class SignatureStore {
  SignatureStore._();

  static final SignatureStore instance = SignatureStore._();

  Uint8List? _cached;
  double? _cachedAspect;

  Future<void> save(Uint8List pngBytes, {double aspect = 3}) async {
    final dir = await AppStorage.instance.ensureDataSubDir('signatures');
    final f = File('${dir.path}${Platform.pathSeparator}signature.png');
    await f.writeAsBytes(pngBytes, flush: true);
    _cached = pngBytes;
    _cachedAspect = aspect;
  }

  Future<Uint8List?> load() async {
    if (_cached != null) return _cached;
    try {
      final dir = await AppStorage.instance.ensureDataSubDir('signatures');
      final f = File('${dir.path}${Platform.pathSeparator}signature.png');
      if (!f.existsSync()) return null;
      _cached = await f.readAsBytes();
      final decoded = img.decodePng(_cached!);
      if (decoded != null && decoded.height > 0) {
        _cachedAspect = decoded.width / decoded.height;
      }
      return _cached;
    } catch (_) {
      return null;
    }
  }

  Future<double> aspectRatio() async {
    if (_cachedAspect != null) return _cachedAspect!;
    await load();
    return _cachedAspect ?? 3;
  }

  Future<void> clear() async {
    _cached = null;
    _cachedAspect = null;
    try {
      final dir = await AppStorage.instance.ensureDataSubDir('signatures');
      final f = File('${dir.path}${Platform.pathSeparator}signature.png');
      if (f.existsSync()) await f.delete();
    } catch (_) {}
  }

  Future<bool> exists() async => await load() != null;
}

/// Extrae los trazos dibujados como PNG con fondo transparente.
Future<Uint8List?> renderSignaturePng({
  required List<Path> strokes,
  required Size canvasSize,
  required Color color,
}) async {
  if (strokes.isEmpty || canvasSize.isEmpty) return null;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Offset.zero & canvasSize);
  final paint = Paint()
    ..color = color
    ..strokeWidth = 2.4
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;
  for (final path in strokes) {
    canvas.drawPath(path, paint);
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(
      canvasSize.width.round(), canvasSize.height.round());
  try {
    final byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}
