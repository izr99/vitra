import 'package:flutter/material.dart';

import '../../core/glass.dart';
import '../../l10n/app_localizations.dart';

/// Resultado del diálogo de cierre: null = cancelar, true = guardar, false = no.
Future<bool?> showConfirmCloseDialog(
    BuildContext context, List<dynamic> dirtyTabs) async {
  final l10n = AppLocalizations.of(context)!;
  final p = GlassPalette.of(context);
  final names = dirtyTabs
      .map((t) => (t as dynamic).title as String)
      .join(', ');
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black38,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: Colors.transparent,
      contentPadding: EdgeInsets.zero,
      content: GlassPanel(
        floating: true,
        padding: const EdgeInsets.all(20),
        color: p.brightness == Brightness.dark
            ? GlassColors.darkCardActive
            : GlassColors.lightCardActive,
        child: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.confirmCloseTitle,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.confirmCloseBody(names),
                style: TextStyle(
                    fontSize: 13, color: p.textSecondary, height: 1.45),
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
                  GhostButton(
                    label: l10n.confirmCloseDiscard,
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                  ),
                  const SizedBox(width: 8),
                  PrimaryButton(
                    label: l10n.confirmCloseSave,
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
