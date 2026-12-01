import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/glass.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../platform/window_service.dart';
import '../../storage/app_storage.dart';

/// Panel/modal de Ajustes de vidrio ahumado.
Future<void> showSettingsPanel(BuildContext context, AppState appState) {
  final isDark = GlassPalette.brightnessOf(context) == Brightness.dark;
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Settings',
    barrierColor: isDark
        ? Colors.black.withValues(alpha: 0.42)
        : Colors.black.withValues(alpha: 0.16),
    transitionDuration: GlassMotion.normal,
    pageBuilder: (context, animation, secondaryAnimation) {
      return Center(
        child: SettingsPanel(appState: appState),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: GlassMotion.emphasized,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class SettingsPanel extends StatelessWidget {
  const SettingsPanel({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = GlassPalette.of(context);
    final storage = AppStorage.instance;

    return GlassPanel(
      floating: true,
      liquid: false,
      radius: GlassRadius.window,
      color: p.cardActive,
      borderColor: p.isDark
          ? Colors.white.withValues(alpha: 0.22)
          : Colors.black.withValues(alpha: 0.12),
      padding: const EdgeInsets.all(24),
      child: SizedBox(
        width: 420,
        child: AnimatedBuilder(
          animation: appState,
          builder: (context, _) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(AppIcons.settings, size: 17, color: p.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.settingsTitle,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    GlassIconButton(
                      icon: AppIcons.close,
                      tooltip: l10n.commonClose,
                      size: 15,
                      boxSize: 28,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _sectionLabel(l10n.settingsAppearance, p),
                const SizedBox(height: 10),
                _row(
                  label: l10n.settingsTheme,
                  p: p,
                  child: GlassSegmented<ThemePreference>(
                    selected: appState.themePreference,
                    onChanged: (mode) {
                      appState.setThemePreference(mode);
                      WindowService.applyGlassEffect(
                        dark: switch (mode) {
                          ThemePreference.dark => true,
                          ThemePreference.light => false,
                          ThemePreference.system =>
                            WidgetsBinding.instance.platformDispatcher
                                    .platformBrightness ==
                                Brightness.dark,
                        },
                      );
                    },
                    segments: [
                      (ThemePreference.system, AppIcons.themeSystem,
                          l10n.themeSystem),
                      (ThemePreference.light, AppIcons.themeLight,
                          l10n.themeLight),
                      (ThemePreference.dark, AppIcons.themeDark,
                          l10n.themeDark),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _row(
                  label: l10n.settingsLanguage,
                  p: p,
                  child: GlassSegmented<String>(
                    selected: appState.languageCode ?? 'system',
                    onChanged: (code) => appState
                        .setLanguage(code == 'system' ? null : code),
                    segments: [
                      ('system', AppIcons.info, l10n.languageSystem),
                      ('es', AppIcons.file, l10n.languageSpanish),
                      ('en', AppIcons.file, l10n.languageEnglish),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _sectionLabel(l10n.settingsReader, p),
                const SizedBox(height: 10),
                _row(
                  label: l10n.nightMode,
                  p: p,
                  sub: l10n.nightModeHint,
                  child: Switch(
                    value: appState.nightReading,
                    onChanged: (v) => appState.setNightReading(v),
                  ),
                ),
                const SizedBox(height: 18),
                _sectionLabel(l10n.settingsModeSection, p),
                const SizedBox(height: 10),
                _modeCard(context, p, l10n, storage),
                if (storage.hasWriteError) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(AppIcons.alert, size: 14, color: p.danger),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.writeErrorWarning,
                          style: TextStyle(
                              fontSize: 12, color: p.danger, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, GlassPalette p) => Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: p.textSecondary,
          fontFamily: 'KodeMono',
        ),
      );

  Widget _row({
    required String label,
    required GlassPalette p,
    String? sub,
    required Widget child,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                    fontSize: 13.5,
                    color: p.textPrimary,
                    fontFamily: 'KodeMono'),
              ),
              if (sub != null) ...[
                const SizedBox(height: 3),
                Text(
                  sub,
                  style: TextStyle(
                      fontSize: 11.5,
                      color: p.textSecondary,
                      height: 1.35,
                      fontFamily: 'KodeMono'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        child,
      ],
    );
  }

  Widget _modeCard(
    BuildContext context,
    GlassPalette p,
    AppLocalizations l10n,
    AppStorage storage,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(GlassRadius.card),
        border: Border.all(
          color: p.isDark
              ? Colors.white.withValues(alpha: 0.14)
              : Colors.black.withValues(alpha: 0.09),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: p.hover,
              borderRadius: BorderRadius.circular(GlassRadius.button),
            ),
            child: Icon(
              storage.isPortable ? AppIcons.download : AppIcons.save,
              size: 16,
              color: p.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      storage.isPortable
                          ? l10n.modePortable
                          : l10n.modeInstalled,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.textPrimary,
                        fontFamily: 'KodeMono',
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: p.accent.withValues(alpha: 0.14),
                        borderRadius:
                            BorderRadius.circular(GlassRadius.pill),
                      ),
                      child: Text(
                        'v1.0.0',
                        style: TextStyle(
                          fontSize: 10,
                          color: p.accent,
                          fontFamily: 'KodeMono',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  storage.isPortable
                      ? l10n.portableHint
                      : l10n.installedHint,
                  style: TextStyle(
                    fontSize: 11,
                    color: p.textSecondary,
                    height: 1.3,
                    fontFamily: 'KodeMono',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${l10n.dataFolder}: ${storage.dataDir.path}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: p.textSecondary,
                    fontFamily: 'KodeMono',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
