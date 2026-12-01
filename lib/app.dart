import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:window_manager/legacy.dart' as wm;

import 'core/app_theme.dart';
import 'engine/save_service.dart';
import 'l10n/app_localizations.dart';
import 'platform/password_provider.dart';
import 'platform/window_service.dart';
import 'state/app_state.dart';
import 'state/open_requests.dart';
import 'state/tabs_state.dart';
import 'storage/app_storage.dart';
import 'ui/dialogs/confirm_close_dialog.dart';
import 'ui/shell/app_shell.dart';

/// Aplicación raíz: tema, idioma y servicios globales.
class PdfProApp extends StatefulWidget {
  const PdfProApp({super.key});

  @override
  State<PdfProApp> createState() => _PdfProAppState();
}

class _PdfProAppState extends State<PdfProApp>
    with wm.WindowListener, WidgetsBindingObserver {
  late final AppState appState;
  late final TabsState tabsState;
  late final DialogPasswordProvider passwordProvider;
  StreamSubscription<List<String>>? _openSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    passwordProvider = DialogPasswordProvider();
    appState = AppState(storage: AppStorage.instance);
    tabsState = TabsState(
      appState: appState,
      passwordProvider: passwordProvider,
    );

    appState.load().then((_) {
      WindowService.applyGlassEffect(dark: _resolveBrightness() == Brightness.dark);
    });

    wm.windowManager.addListener(this);
    _openSub = OpenRequests.listen((args) {
      tabsState.openArgs(args);
      WindowService.focus();
    });
  }

  Brightness _resolveBrightness() {
    final mode = appState.themeMode;
    if (mode == ThemeMode.light) return Brightness.light;
    if (mode == ThemeMode.dark) return Brightness.dark;
    return WidgetsBinding.instance.platformDispatcher.platformBrightness;
  }

  @override
  void didChangePlatformBrightness() {
    super.didChangePlatformBrightness();
    WindowService.applyGlassEffect(
        dark: _resolveBrightness() == Brightness.dark);
    setState(() {});
  }

  @override
  void onWindowClose() async {
    // Confirmación de cierre con cambios sin guardar.
    final dirtyTabs = tabsState.tabs.where((t) => t.dirty).toList();
    final context = rootNavigatorKey.currentContext;
    if (dirtyTabs.isEmpty || context == null || !context.mounted) {
      await WindowService.destroy();
      return;
    }
    final save = await showConfirmCloseDialog(context, dirtyTabs);
    if (save == null) return; // Cancelado.
    if (save) {
      final l10n = AppLocalizations.of(context)!;
      for (final tab in dirtyTabs) {
        try {
          await SaveService.save(tab, l10n);
        } catch (_) {
          // No bloquear el cierre si un guardado falla.
        }
      }
    }
    await WindowService.destroy();
  }

  @override
  void dispose() {
    _openSub?.cancel();
    wm.windowManager.removeListener(this);
    WidgetsBinding.instance.removeObserver(this);
    tabsState.dispose();
    appState.dispose();
    super.dispose();
  }

@override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([appState, tabsState]),
      builder: (context, _) {
        return InheritedThemeMode(
          themeMode: appState.themeMode,
          child: LiquidGlassWidgets.wrap(
            // Puente ThemeMode -> brillo del motor de vidrio iOS 27 Liquid Glass.
            brightnessResolver: Theme.maybeBrightnessOf,
            respectSystemAccessibility: true,
            theme: const GlassThemeData.ios27(),
            child: MaterialApp(
              navigatorKey: rootNavigatorKey,
              title: 'VITRA',
              theme: buildGlassTheme(ThemeMode.light),
              darkTheme: buildGlassTheme(ThemeMode.dark),
              themeMode: appState.themeMode,
              locale: appState.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              debugShowCheckedModeBanner: false,
              // Material transparente: el vidrio se ve bajo la app.
              builder: (context, child) => Material(
                type: MaterialType.transparency,
                child: child!,
              ),
              home: AppShell(appState: appState, tabsState: tabsState),
            ),
          ),
        );
      },
    );
  }
}

/// Utilidades de plataforma compartidas.
bool get isMacOSPlatform =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

bool get isWindowsPlatform =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;
