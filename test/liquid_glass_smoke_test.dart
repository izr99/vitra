import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lgw;
import 'package:pdf_pro/core/glass.dart';

void main() {
  testWidgets('LiquidGlass renders child inside Row/Column without exceptions',
      (tester) async {
    await tester.pumpWidget(
      lgw.LiquidGlassWidgets.wrap(
        brightnessResolver: Theme.maybeBrightnessOf,
        theme: const lgw.GlassThemeData.ios27(),
        child: MaterialApp(
          theme: buildGlassTheme(ThemeMode.dark),
          home: Scaffold(
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                LiquidGlass(
                  radius: 25,
                  floating: true,
                  child: const SizedBox(
                    height: 50,
                    child: Center(child: VitraBrandMark()),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LiquidGlass(
                        radius: 30,
                        floating: true,
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 9),
                        child: const SizedBox(
                          width: 42,
                          child: Column(
                            children: [
                              Icon(Icons.home),
                              Spacer(),
                              Icon(Icons.dark_mode),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: LiquidGlass(
                          radius: GlassRadius.window,
                          floating: true,
                          child: const Center(child: Text('CONTENT_VISIBLE')),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('VITRA'), findsOneWidget);
    expect(find.text('CONTENT_VISIBLE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'LiquidGlass(floating: true) preserves stateful child across Dark/Light toggles',
      (tester) async {
    int initCount = 0;
    int disposeCount = 0;
    final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.dark);

    await tester.pumpWidget(
      ValueListenableBuilder<ThemeMode>(
        valueListenable: themeNotifier,
        builder: (context, mode, _) => InheritedThemeMode(
          themeMode: mode,
          child: lgw.LiquidGlassWidgets.wrap(
            brightnessResolver: Theme.maybeBrightnessOf,
            theme: const lgw.GlassThemeData.ios27(),
            child: MaterialApp(
              theme: buildGlassTheme(ThemeMode.light),
              darkTheme: buildGlassTheme(ThemeMode.dark),
              themeMode: mode,
              home: Scaffold(
                backgroundColor: Colors.transparent,
                body: LiquidGlass(
                  radius: GlassRadius.window,
                  floating: true,
                  child: _StateCounterProbe(
                    onInit: () => initCount++,
                    onDispose: () => disposeCount++,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(initCount, 1);
    expect(disposeCount, 0);

    // Toggle dark -> light -> dark -> light: child must NEVER unmount/remount.
    themeNotifier.value = ThemeMode.light;
    await tester.pumpAndSettle();
    expect(initCount, 1);
    expect(disposeCount, 0);

    themeNotifier.value = ThemeMode.dark;
    await tester.pumpAndSettle();
    expect(initCount, 1);
    expect(disposeCount, 0);

    themeNotifier.value = ThemeMode.light;
    await tester.pumpAndSettle();
    expect(initCount, 1);
    expect(disposeCount, 0);
  });
}

class _StateCounterProbe extends StatefulWidget {
  const _StateCounterProbe({
    required this.onInit,
    required this.onDispose,
  });

  final VoidCallback onInit;
  final VoidCallback onDispose;

  @override
  State<_StateCounterProbe> createState() => _StateCounterProbeState();
}

class _StateCounterProbeState extends State<_StateCounterProbe> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const Center(child: Text('PROBE'));
}
