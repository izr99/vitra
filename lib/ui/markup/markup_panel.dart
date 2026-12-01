import 'package:flutter/material.dart';

import '../../core/glass.dart';
import '../../l10n/app_localizations.dart';
import '../../state/editor_state.dart';
import '../../state/tabs_state.dart';

/// Panel lateral de herramientas de marcado.
class MarkupPanel extends StatelessWidget {
  const MarkupPanel({super.key, required this.tabsState});

  final TabsState tabsState;

  @override
  Widget build(BuildContext context) {
    final tab = tabsState.active!;
    final l10n = AppLocalizations.of(context)!;
    final p = GlassPalette.of(context);
    return AnimatedBuilder(
      animation: tab.editor,
      builder: (context, _) {
        final editor = tab.editor;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                l10n.panelMarkup.toUpperCase(),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                  color: p.textSecondary,
                  fontFamily: 'KodeMono',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Text(
                l10n.markupToolHint,
                style: TextStyle(
                  fontSize: 11,
                  color: p.textSecondary,
                  height: 1.35,
                  fontFamily: 'KodeMono',
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  _ToolTile(
                    icon: AppIcons.highlighter,
                    label: l10n.markupHighlight,
                    selected: editor.tool == MarkupTool.highlight,
                    palette: p,
                    onTap: () => editor.setTool(editor.tool ==
                            MarkupTool.highlight
                        ? MarkupTool.none
                        : MarkupTool.highlight),
                  ),
                  AnimatedCrossFade(
                    duration: GlassMotion.fast,
                    crossFadeState: editor.tool == MarkupTool.highlight
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    firstChild: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                      child: Row(
                        children: [
                          for (final (name, color) in highlightColors)
                            Expanded(
                              child: GestureDetector(
                                onTap: () => editor.setColor(color),
                                child: Tooltip(
                                  message: switch (name) {
                                    'yellow' => l10n.markupColorYellow,
                                    'green' => l10n.markupColorGreen,
                                    'pink' => l10n.markupColorPink,
                                    _ => l10n.markupColorBlue,
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(
                                        milliseconds: 150),
                                    height: 22,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 3),
                                    decoration: BoxDecoration(
                                      color:
                                          Color(color | 0xFF000000),
                                      borderRadius:
                                          BorderRadius.circular(6),
                                      border: Border.all(
                                        color: editor.currentColor ==
                                                color
                                            ? p.textPrimary
                                            : Colors.transparent,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    secondChild: const SizedBox(width: double.infinity),
                  ),
                  _ToolTile(
                    icon: AppIcons.underline,
                    label: l10n.markupUnderline,
                    selected: editor.tool == MarkupTool.underline,
                    palette: p,
                    onTap: () => editor.setTool(editor.tool ==
                            MarkupTool.underline
                        ? MarkupTool.none
                        : MarkupTool.underline),
                  ),
                  _ToolTile(
                    icon: AppIcons.strike,
                    label: l10n.markupStrike,
                    selected: editor.tool == MarkupTool.strike,
                    palette: p,
                    onTap: () => editor.setTool(
                        editor.tool == MarkupTool.strike
                            ? MarkupTool.none
                            : MarkupTool.strike),
                  ),
                  _ToolTile(
                    icon: AppIcons.eraser,
                    label: l10n.markupErase,
                    selected: editor.tool == MarkupTool.eraser,
                    palette: p,
                    onTap: () => editor.setTool(
                        editor.tool == MarkupTool.eraser
                            ? MarkupTool.none
                            : MarkupTool.eraser),
                  ),
                  const Divider(height: 18),
                  _ToolTile(
                    icon: AppIcons.ink,
                    label: l10n.editInk,
                    selected: editor.tool == MarkupTool.ink,
                    palette: p,
                    onTap: () => editor.setTool(
                        editor.tool == MarkupTool.ink
                            ? MarkupTool.none
                            : MarkupTool.ink),
                  ),
                  AnimatedCrossFade(
                    duration: GlassMotion.fast,
                    crossFadeState: editor.tool == MarkupTool.ink
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    firstChild: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                      child: Row(
                        children: [
                          for (final (name, color) in highlightColors)
                            Expanded(
                              child: GestureDetector(
                                onTap: () => editor.setColor(color),
                                child: Tooltip(
                                  message: switch (name) {
                                    'yellow' => l10n.markupColorYellow,
                                    'green' => l10n.markupColorGreen,
                                    'pink' => l10n.markupColorPink,
                                    _ => l10n.markupColorBlue,
                                  },
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 150),
                                    height: 22,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 3),
                                    decoration: BoxDecoration(
                                      color: Color(color | 0xFF000000),
                                      borderRadius:
                                          BorderRadius.circular(6),
                                      border: Border.all(
                                        color:
                                            editor.currentColor == color
                                                ? p.textPrimary
                                                : Colors.transparent,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    secondChild: const SizedBox(width: double.infinity),
                  ),
                  _ToolTile(
                    icon: AppIcons.signature,
                    label: l10n.editSignature,
                    selected: editor.tool == MarkupTool.signature,
                    palette: p,
                    onTap: () => editor.setTool(
                        editor.tool == MarkupTool.signature
                            ? MarkupTool.none
                            : MarkupTool.signature),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: GhostButton(
                      label: l10n.shortcutsUndo,
                      icon: AppIcons.undo,
                      onPressed: editor.undoStack.isNotEmpty
                          ? () => editor.undo()
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GhostButton(
                      label: l10n.shortcutsRedo,
                      icon: AppIcons.redo,
                      onPressed: editor.redoStack.isNotEmpty
                          ? () => editor.redo()
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ToolTile extends StatefulWidget {
  const _ToolTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final GlassPalette palette;
  final VoidCallback onTap;

  @override
  State<_ToolTile> createState() => _ToolTileState();
}

class _ToolTileState extends State<_ToolTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: GlassMotion.fast,
          curve: GlassMotion.emphasized,
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: widget.selected
                ? GlassColors.electricBlue
                : (_hover ? p.hover : Colors.transparent),
            borderRadius: BorderRadius.circular(GlassRadius.button),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: widget.selected
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: widget.selected ? Colors.white : p.textPrimary,
                    fontFamily: 'KodeMono',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                widget.icon,
                size: 16,
                color: widget.selected ? Colors.white : p.textPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
