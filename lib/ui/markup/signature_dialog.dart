import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/glass.dart';
import '../../engine/signature_store.dart';
import '../../l10n/app_localizations.dart';

/// Diálogo para dibujar la firma (se guarda para reutilizar).
Future<Uint8List?> showSignatureDialog(BuildContext context) {
  return showDialog<Uint8List?>(
    context: context,
    barrierColor: Colors.black38,
    builder: (_) => const _SignatureDialog(),
  );
}

/// Diálogo de texto libre (reutilizado para texto y notas adhesivas).
Future<String?> showFreeTextDialog(
  BuildContext context, {
  String? title,
  String? hint,
}) {
  final controller = TextEditingController();
  final focus = FocusNode();
  final p = GlassPalette.of(context);
  final l10n = AppLocalizations.of(context)!;
  return showDialog<String?>(
    context: context,
    barrierColor: Colors.black38,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: Colors.transparent,
      contentPadding: EdgeInsets.zero,
      content: GlassPanel(
        floating: true,
        padding: const EdgeInsets.all(20),
        color: p.cardActive,
        child: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title ?? l10n.editFreeText,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary),
              ),
              const SizedBox(height: 14),
              GlassTextField(
                controller: controller,
                focusNode: focus,
                autofocus: true,
                hint: hint ?? l10n.textPlaceholder,
                onSubmitted: (v) => Navigator.of(dialogContext).pop(v),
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
    ),
  ).whenComplete(() {
    controller.dispose();
    focus.dispose();
  });
}

class _SignatureDialog extends StatefulWidget {
  const _SignatureDialog();

  @override
  State<_SignatureDialog> createState() => _SignatureDialogState();
}

class _SignatureDialogState extends State<_SignatureDialog> {
  final List<ui.Path> _strokes = [];
  ui.Path? _current;
  bool _hasSavedSignature = false;

  @override
  void initState() {
    super.initState();
    SignatureStore.instance.exists().then((v) {
      if (mounted) setState(() => _hasSavedSignature = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    const inkColor = GlassColors.obsidian;
    return AlertDialog(
      backgroundColor: Colors.transparent,
      contentPadding: EdgeInsets.zero,
      content: GlassPanel(
        floating: true,
        padding: const EdgeInsets.all(20),
        color: p.brightness == Brightness.dark
            ? GlassColors.darkCardActive
            : GlassColors.lightCardActive,
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.signatureTitle,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary),
              ),
              const SizedBox(height: 12),
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(GlassRadius.card),
                  border: Border.all(color: p.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(GlassRadius.card),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (details) {
                      setState(() {
                        _current = ui.Path()
                          ..moveTo(details.localPosition.dx,
                              details.localPosition.dy);
                      });
                    },
                    onPanUpdate: (details) {
                      _current?.lineTo(details.localPosition.dx,
                          details.localPosition.dy);
                      setState(() {});
                    },
                    onPanEnd: (_) {
                      if (_current != null) _strokes.add(_current!);
                      _current = null;
                      setState(() {});
                    },
                    child: CustomPaint(
                      painter: _SignaturePainter(
                        strokes: _strokes,
                        current: _current,
                        color: inkColor,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  GhostButton(
                    label: l10n.signatureClear,
                    onPressed: () => setState(() {
                      _strokes.clear();
                      _current = null;
                    }),
                  ),
                  const Spacer(),
                  if (_hasSavedSignature)
                    GhostButton(
                      label: l10n.signatureInsert,
                      icon: AppIcons.check,
                      onPressed: () =>
                          Navigator.of(context).pop(Uint8List(0)),
                    ),
                  const SizedBox(width: 8),
                  PrimaryButton(
                    label: l10n.signatureInsert,
                    onPressed: _strokes.isEmpty
                        ? null
                        : () async {
                            final png = await renderSignaturePng(
                              strokes: _strokes,
                              canvasSize: const Size(400, 150),
                              color: Colors.black,
                            );
                            if (png != null && png.isNotEmpty) {
                              await SignatureStore.instance.save(
                                png,
                                aspect: 400 / 150,
                              );
                            }
                            if (context.mounted) {
                              Navigator.of(context).pop(png);
                            }
                          },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter({
    required this.strokes,
    required this.current,
    required this.color,
  });

  final List<ui.Path> strokes;
  final ui.Path? current;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final path in [...strokes, if (current != null) current!]) {
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter old) => true;
}
