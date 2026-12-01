import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/app_theme.dart';
import '../../core/glass.dart';
import '../../l10n/app_localizations.dart';
import '../../state/tabs_state.dart';

/// Panel de índice/marcadores del PDF.
class OutlinePanel extends StatelessWidget {
  const OutlinePanel({super.key, required this.tabsState});

  final TabsState tabsState;

  @override
  Widget build(BuildContext context) {
    final tab = tabsState.active!;
    final l10n = AppLocalizations.of(context)!;
    final p = GlassPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: Text(
            l10n.panelOutline.toUpperCase(),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
              color: p.textSecondary,
              fontFamily: 'KodeMono',
            ),
          ),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: tab,
            builder: (context, _) {
              if (!tab.outlineLoaded) {
                return const Center(
                    child: CircularProgressIndicator(strokeWidth: 2));
              }
              if (tab.outline.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.noOutline,
                    style: TextStyle(
                        fontSize: 12, color: p.textSecondary, height: 1.4),
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                children: [
                  for (final node in tab.outline)
                    OutlineTile(
                      node: node,
                      tab: tab,
                      depth: 0,
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class OutlineTile extends StatefulWidget {
  const OutlineTile({
    super.key,
    required this.node,
    required this.tab,
    required this.depth,
  });

  final PdfOutlineNode node;
  final DocumentTab tab;
  final int depth;

  @override
  State<OutlineTile> createState() => _OutlineTileState();
}

class _OutlineTileState extends State<OutlineTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final node = widget.node;
    final hasChildren = node.children.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => widget.tab.goToDest(node.dest),
          child: Padding(
            padding: EdgeInsets.only(
              left: 8.0 + widget.depth * 14,
              right: 8,
              top: 7,
              bottom: 7,
            ),
            child: Row(
              children: [
                if (hasChildren)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: AnimatedRotation(
                        turns: _expanded ? 0.25 : 0,
                        duration: const Duration(milliseconds: 180),
                        child: Icon(AppIcons.chevronRight,
                            size: 13, color: p.textSecondary),
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 17),
                Expanded(
                  child: Text(
                    node.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: p.textPrimary,
                      fontFamily: 'KodeMono',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (hasChildren && _expanded)
          for (final child in node.children)
            OutlineTile(
              node: child,
              tab: widget.tab,
              depth: widget.depth + 1,
            ),
      ],
    );
  }
}
