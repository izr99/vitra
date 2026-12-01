import 'package:flutter/material.dart';

import '../../core/glass.dart';
import '../../l10n/app_localizations.dart';
import '../../state/editor_state.dart';
import '../../state/tabs_state.dart';

/// Píldora flotante con la herramienta activa (top-center del visor).
class MarkupPill extends StatelessWidget {
  const MarkupPill({super.key, required this.tab});

  final DocumentTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = GlassPalette.of(context);
    return AnimatedBuilder(
      animation: tab.editor,
      builder: (context, _) {
        final editor = tab.editor;
        if (editor.tool == MarkupTool.none) return const SizedBox.shrink();
        final label = switch (editor.tool) {
          MarkupTool.highlight => l10n.markupHighlight,
          MarkupTool.underline => l10n.markupUnderline,
          MarkupTool.strike => l10n.markupStrike,
          MarkupTool.eraser => l10n.markupErase,
          MarkupTool.freeText => l10n.editFreeText,
          MarkupTool.ink => l10n.editInk,
          MarkupTool.note => l10n.editNote,
          MarkupTool.signature => l10n.editSignature,
          MarkupTool.none => '',
        };
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: p.cardActive,
            borderRadius: BorderRadius.circular(GlassRadius.pill),
            border: Border.all(color: p.border),
            boxShadow: [
              BoxShadow(
                blurRadius: 16,
                offset: const Offset(0, 6),
                color: Colors.black.withValues(alpha: p.isDark ? 0.36 : 0.14),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (editor.tool == MarkupTool.highlight ||
                  editor.tool == MarkupTool.ink)
                for (final (name, color) in highlightColors)
                  _ColorDot(
                    color: Color(color | 0xFF000000),
                    selected: editor.currentColor == color,
                    tooltip: switch (name) {
                      'yellow' => l10n.markupColorYellow,
                      'green' => l10n.markupColorGreen,
                      'pink' => l10n.markupColorPink,
                      _ => l10n.markupColorBlue,
                    },
                    onTap: () => editor.setColor(color),
                  ),
              if (editor.tool == MarkupTool.highlight ||
                  editor.tool == MarkupTool.ink)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Container(
                      width: 1, height: 14, color: p.border),
                ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: p.textPrimary,
                  fontFamily: 'KodeMono',
                ),
              ),
              const SizedBox(width: 6),
              GlassIconButton(
                icon: AppIcons.undo,
                tooltip: l10n.shortcutsUndo,
                size: 14,
                boxSize: 24,
                onPressed:
                    editor.undoStack.isNotEmpty ? editor.undo : null,
              ),
              GlassIconButton(
                icon: AppIcons.redo,
                tooltip: l10n.shortcutsRedo,
                size: 14,
                boxSize: 24,
                onPressed:
                    editor.redoStack.isNotEmpty ? editor.redo : null,
              ),
              GlassIconButton(
                icon: AppIcons.close,
                tooltip: l10n.commonDone,
                size: 14,
                boxSize: 24,
                onPressed: () => editor.setTool(MarkupTool.none),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ColorDot extends StatefulWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.tooltip,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final String tooltip;
  final VoidCallback onTap;

  @override
  State<_ColorDot> createState() => _ColorDotState();
}

class _ColorDotState extends State<_ColorDot> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: widget.selected ? 18 : 14,
            height: widget.selected ? 18 : 14,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
              border: Border.all(
                color: widget.selected
                    ? Colors.white
                    : (_hover ? Colors.white54 : Colors.transparent),
                width: 1.5,
              ),
              boxShadow: widget.selected
                  ? [BoxShadow(color: widget.color.withValues(alpha: 0.5), blurRadius: 6)]
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
