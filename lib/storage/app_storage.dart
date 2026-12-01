import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Almacenamiento dual (Instalado / Portable).
///
/// - Portable: existe `portable.flag` junto al ejecutable o se compiló con
///   `--dart-define=PORTABLE=true`. Todo se guarda en `<exe>/data/`.
/// - Instalado: se guarda en `getApplicationSupportDirectory()` (%APPDATA% solo
///   en modo instalado).
///
/// Escrituras JSON atómicas: se escribe a `.tmp`, se valida y se reemplaza.
class AppStorage {
  AppStorage._();

  static final AppStorage instance = AppStorage._();

  bool _isPortable = false;
  Directory? _dataDir;
  Directory? _cacheDir;
  bool hasWriteError = false;

  bool get isPortable => _isPortable;
  Directory get dataDir => _dataDir!;
  Directory get cacheDir => _cacheDir!;

  /// Inicializa el modo y crea las carpetas necesarias.
  Future<void> init() async {
    _isPortable = const bool.fromEnvironment('PORTABLE') || _flagFileExists();
    Directory base;
    if (_isPortable) {
      final exeDir = File(Platform.resolvedExecutable).parent;
      // Flutter Windows: exe está en <raiz>\vitra.exe -> data junto al exe.
      base = Directory(p.join(exeDir.path, 'data'));
    } else {
      base = await getApplicationSupportDirectory();
    }
    _dataDir = base;
    _cacheDir = Directory(p.join(base.path, 'cache'));
    try {
      await _dataDir!.create(recursive: true);
      await _cacheDir!.create(recursive: true);
      // Comprueba que realmente se puede escribir (carpeta portable en disco
      // de solo lectura, etc.).
      final probe = File(p.join(_dataDir!.path, '.write_test'));
      await probe.writeAsString('ok');
      await probe.delete();
      hasWriteError = false;
    } catch (_) {
      hasWriteError = true;
    }
  }

  bool _flagFileExists() {
    try {
      final exeFile = File(Platform.resolvedExecutable);
      return File(p.join(exeFile.parent.path, 'portable.flag')).existsSync();
    } catch (_) {
      return false;
    }
  }

  /// Ruta de un archivo de datos dentro de la carpeta de datos.
  String filePath(String name) => p.join(dataDir.path, name);

  /// Lee un archivo JSON; devuelve `null` si no existe o está corrupto.
  Map<String, dynamic>? readJson(String name) {
    try {
      final f = File(p.join(dataDir.path, name));
      if (!f.existsSync()) return null;
      final text = f.readAsStringSync();
      if (text.trim().isEmpty) return null;
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('AppStorage.readJson($name) failed: $e');
      return null;
    }
  }

  /// Escritura atómica: `.tmp` -> valida -> reemplaza. Nunca deja el archivo
  /// original corrupto.
  Future<bool> writeJsonAtomic(String name, Map<String, dynamic> data) async {
    if (hasWriteError) return false;
    final target = File(p.join(dataDir.path, name));
    final tmp = File('${target.path}.tmp');
    try {
      final text = const JsonEncoder.withIndent('  ').convert(data);
      final sink = tmp.openWrite();
      sink.write(text);
      await sink.flush();
      await sink.close();
      // Validación de integridad: el temporal debe ser JSON válido y completo.
      final check = jsonDecode(await tmp.readAsString());
      if (check is! Map<String, dynamic>) throw const FormatException();
      if (target.existsSync()) {
        try {
          target.deleteSync();
        } catch (_) {
          // En Windows el replace puede fallar si el destino está bloqueado.
        }
      }
      try {
        await tmp.rename(target.path);
      } on FileSystemException {
        // Último intento: copiar si rename falla (unidades distintas, etc.).
        await tmp.copy(target.path);
        if (tmp.existsSync()) tmp.deleteSync();
      }
      return true;
    } catch (e) {
      debugPrint('AppStorage.writeJsonAtomic($name) failed: $e');
      if (tmp.existsSync()) {
        try {
          tmp.deleteSync();
        } catch (_) {}
      }
      return false;
    }
  }

  /// Subcarpeta para cachés (miniaturas, firmas, etc.).
  Future<Directory> ensureSubDir(String name) async {
    final dir = Directory(p.join(cacheDir.path, name));
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  /// Subcarpeta persistente (firmas) dentro de data.
  Future<Directory> ensureDataSubDir(String name) async {
    final dir = Directory(p.join(dataDir.path, name));
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }
}
