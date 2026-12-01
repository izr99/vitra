import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../core/glass.dart';
import '../l10n/app_localizations.dart';

/// Clave global del navegador para mostrar diálogos desde servicios.
final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>();

/// Proveedor de contraseñas basado en diálogo de vidrio.
///
/// pdfrx lo invoca cuando el PDF está cifrado; mostramos un diálogo y
/// resolvemos el Future con la contraseña (o null si el usuario cancela).
class DialogPasswordProvider {
  final Map<String, String?> _sessionPasswords = {};

  /// Devuelve un provider para un documento concreto.
  PdfPasswordProvider forDocument(String path) {
    return () async {
      if (_sessionPasswords.containsKey(path)) {
        return _sessionPasswords[path];
      }
      final context = rootNavigatorKey.currentContext;
      if (context == null) return null;
      final password = await showGlassPasswordDialog(context);
      if (password != null) {
        _sessionPasswords[path] = password;
      }
      return password;
    };
  }
}

/// Diálogo de contraseña estilo vidrio ahumado.
Future<String?> showGlassPasswordDialog(BuildContext context) {
  final controller = TextEditingController();
  final focus = FocusNode();
  final p = GlassPalette.of(context);
  final l10n = AppLocalizations.of(context)!;
  return showDialog<String?>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black38,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: Colors.transparent,
        contentPadding: EdgeInsets.zero,
        insetPadding: const EdgeInsets.symmetric(horizontal: 48),
        content: GlassPanel(
          floating: true,
          padding: const EdgeInsets.all(20),
          color: p.brightness == Brightness.dark
              ? GlassColors.darkCardActive
              : GlassColors.lightCardActive,
          child: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(AppIcons.alert, size: 18, color: p.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.errorPasswordTitle,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.errorPasswordMessage,
                  style: TextStyle(
                      fontSize: 13, color: p.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 14),
                GlassTextField(
                  controller: controller,
                  focusNode: focus,
                  autofocus: true,
                  hint: l10n.errorPasswordHint,
                  onSubmitted: (value) =>
                      Navigator.of(dialogContext).pop(value),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GhostButton(
                      label: l10n.commonCancel,
                      onPressed: () => Navigator.of(dialogContext).pop(null),
                    ),
                    const SizedBox(width: 8),
                    PrimaryButton(
                      label: l10n.commonOk,
                      onPressed: () =>
                          Navigator.of(dialogContext).pop(controller.text),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  ).whenComplete(() => focus.dispose());
}
