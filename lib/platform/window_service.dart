import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_acrylic/flutter_acrylic.dart';
import 'package:window_manager/legacy.dart' as wm;

import '../core/app_theme.dart';

/// Configuración de la ventana nativa y del vidrio difuminado transparente.
class WindowService {
  WindowService._();

  static const Size defaultSize = Size(1240, 820);
  static const Size minSize = Size(840, 560);

  static Future<void> init() async {
    await Window.initialize();
    await wm.windowManager.ensureInitialized();

    if (Platform.isWindows) {
      // Frameless evita fugas de borde con Acrylic (TitleBarStyle.hidden no).
      await wm.windowManager.setAsFrameless();
    }

    await wm.windowManager.waitUntilReadyToShow(
      wm.WindowOptions(
        size: defaultSize,
        minimumSize: minSize,
        center: true,
        title: 'VITRA',
        fullScreen: false,
        skipTaskbar: false,
      ),
      () async {
        await wm.windowManager.show();
        await wm.windowManager.focus();
        // La ventana debe quedar SIEMPRE visible: si el sistema la colocó
        // fuera de pantalla (multimonitor / posición restaurada), la movemos
        // a una zona visible del escritorio principal.
        try {
          final pos = await wm.windowManager.getPosition();
          if (pos.dx < 60 || pos.dy < 60 || pos.dx > 20000 || pos.dy > 20000) {
            await wm.windowManager.setPosition(const Offset(80, 80));
          }
        } catch (_) {}
      },
    );
    await wm.windowManager.setPreventClose(true);
    await applyGlassEffect(
      dark: WidgetsBinding
              .instance.platformDispatcher.platformBrightness ==
          Brightness.dark,
    );
  }

  /// Aplica el desenfoque nativo de Windows 11 (`WindowEffect.acrylic` via DWM
  /// hardware-composited): nunca desaparece ni parpadea al mover la ventana.
  static Future<void> applyGlassEffect({required bool dark}) async {
    if (Platform.isWindows) {
      final c = dark ? GlassColors.darkBase : GlassColors.lightBase;
      try {
        await Window.setEffect(
          effect: WindowEffect.acrylic,
          color: c,
          dark: dark,
        );
      } catch (_) {
        try {
          await Window.setEffect(
            effect: WindowEffect.mica,
            color: c,
            dark: dark,
          );
        } catch (_) {}
      }
    } else if (Platform.isMacOS) {
      try {
        await Window.makeTitlebarTransparent();
        await Window.enableFullSizeContentView();
        await Window.setEffect(
          effect: dark ? WindowEffect.hudWindow : WindowEffect.underPageBackground,
          dark: dark,
        );
        await Window.overrideMacOSBrightness(dark: dark);
      } catch (_) {}
    }
  }

  static Future<void> setFullScreen(bool fullScreen) async {
    await wm.windowManager.setFullScreen(fullScreen);
  }

  static Future<bool> isMaximized() => wm.windowManager.isMaximized();

  static Future<void> close() => wm.windowManager.close();

  static Future<void> destroy() => wm.windowManager.destroy();

  static Future<void> minimize() => wm.windowManager.minimize();

  static Future<void> toggleMaximize() async {
    if (await wm.windowManager.isMaximized()) {
      await wm.windowManager.unmaximize();
    } else {
      await wm.windowManager.maximize();
    }
  }

  static Future<void> focus() => wm.windowManager.focus();
}
