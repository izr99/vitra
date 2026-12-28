import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:windows_single_instance/windows_single_instance.dart';

import 'app.dart';
import 'platform/window_service.dart';
import 'state/open_requests.dart';
import 'storage/app_storage.dart';

/// Punto de entrada. `args` contiene las rutas .pdf pasadas al ejecutable
/// (funciona en modo instalado y portable).
Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Limita la caché global de imágenes de Flutter para reducir el uso de RAM
  // (por defecto en escritorio reserva hasta 100 MB / 1000 imágenes).
  PaintingBinding.instance.imageCache.maximumSizeBytes = 32 * 1024 * 1024;
  PaintingBinding.instance.imageCache.maximumSize = 200;

  // Liquid Glass: precompila los shaders (evita flash/jank en el 1er frame).
  await LiquidGlassWidgets.initialize();

  // Diagnóstico: captura la traza completa de errores de framework.
  FlutterError.onError = (details) {
    debugPrint('FRAMEWORK_ERROR: ${details.exceptionAsString()}');
    final stack = details.stack?.toString() ?? '';
    debugPrint('STACK >>>');
    for (final line in stack.split('\n').take(40)) {
      debugPrint('  $line');
    }
    debugPrint('<<< STACK');
  };

  // Motor PDFium nativo.
  await pdfrxFlutterInitialize();

  // Almacenamiento dual (detecta modo portable).
  await AppStorage.instance.init();

  // Ventana sin bordes + vidrio ahumado nativo.
  await WindowService.init();

  // Instancia única (solo Windows): recibe archivos de otras instancias.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
    try {
      await WindowsSingleInstance.ensureSingleInstance(
        args,
        'com-pdfpro-pdfpro-single',
        onSecondWindow: (secondArgs) => OpenRequests.emit(secondArgs),
      );
    } catch (_) {
      // Si el plugin no está disponible seguimos sin instancia única.
    }
  }

  if (OpenRequests.pdfArgs(args).isNotEmpty) {
    OpenRequests.emit(args);
  }

  runApp(const PdfProApp());
}
