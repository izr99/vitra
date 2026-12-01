import 'package:flutter/material.dart';

import '../../core/glass.dart';
import '../../l10n/app_localizations.dart';
import '../../state/tabs_state.dart';

/// Franja de pestañas multi-documento dentro de la barra superior flotante.
class TabsBar extends StatelessWidget {
  const TabsBar({super.key, required this.tabsState});

  final TabsState tabsState;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: tabsState,
      builder: (context, _) {
        if (tabsState.tabs.isEmpty) return const SizedBox.shrink();
        return SizedBox(
          height: 34,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Row(
              children: [
                for (var i = 0; i < tabsState.tabs.length; i++)
                  _TabChip(
                    key: ValueKey('tab-${tabsState.tabs[i].path}'),
                    tab: tabsState.tabs[i],
                    active: i == tabsState.activeIndex,
                    palette: p,
                    l10n: l10n,
                    onTap: () => tabsState.setActive(i),
                    onClose: () => tabsState.requestClose(i),
                    onCloseOthers: () => tabsState.closeOthers(i),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TabChip extends StatefulWidget {
  const _TabChip({
    super.key,
    required this.tab,
    required this.active,
    required this.palette,
    required this.l10n,
    required this.onTap,
    required this.onClose,
    required this.onCloseOthers,
  });

  final DocumentTab tab;
  final bool active;
  final GlassPalette palette;
  final AppLocalizations l10n;
  final VoidCallback onTap;
  final VoidCallback onClose;
  final VoidCallback onCloseOthers;

  @override
  State<_TabChip> createState() => _TabChipState();
}

class _TabChipState extends State<_TabChip> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final dark = p.isDark;
    final tab = widget.tab;
    return AnimatedBuilder(
      animation: tab,
      builder: (context, _) {
        return GestureDetector(
          onTap: widget.onTap,
          onTertiaryTapUp: (_) => widget.onClose(),
          onSecondaryTapUp: (details) async {
            final overlay = Overlay.of(context, rootOverlay: true)
                .context
                .findRenderObject() as RenderBox;
            await showMenu<void>(
              context: context,
              position: RelativeRect.fromRect(
                details.globalPosition & const Size(1, 1),
                Offset.zero & overlay.size,
              ),
              color: p.cardActive,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(GlassRadius.card),
                side: BorderSide(color: p.border),
              ),
              items: [
                PopupMenuItem(
                  height: 34,
                  onTap: widget.onClose,
                  child: _menuRow(AppIcons.close, widget.l10n.tabClose, p),
                ),
                PopupMenuItem(
                  height: 34,
                  onTap: widget.onCloseOthers,
                  child:
                      _menuRow(AppIcons.close, widget.l10n.tabCloseOthers, p),
                ),
              ],
            );
          },
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hover = true),
            onExit: (_) => setState(() => _hover = false),
            child: AnimatedContainer(
              duration: GlassMotion.fast,
              curve: GlassMotion.emphasized,
              height: 30,
              constraints: const BoxConstraints(maxWidth: 150),
              margin: const EdgeInsets.only(right: 5),
              padding: const EdgeInsets.only(left: 12, right: 6),
              decoration: BoxDecoration(
                color: widget.active
                    ? (dark
                        ? Colors.white.withValues(alpha: 0.16)
                        : Colors.white.withValues(alpha: 0.56))
                    : (_hover ? p.hover : Colors.transparent),
                borderRadius: BorderRadius.circular(GlassRadius.pill),
                border: widget.active
                    ? Border.all(
                        color: dark
                            ? Colors.white.withValues(alpha: 0.28)
                            : Colors.black.withValues(alpha: 0.12),
                      )
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Tooltip(
                      message: tab.title,
                      child: Text(
                        tab.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              widget.active ? FontWeight.w600 : FontWeight.w400,
                          color:
                              widget.active ? p.textPrimary : p.textSecondary,
                          fontFamily: 'KodeMono',
                        ),
                      ),
                    ),
                  ),
                  if (tab.dirty) ...[
                    const SizedBox(width: 6),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: GlassColors.electricBlue,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                  const SizedBox(width: 4),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onClose,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        AppIcons.close,
                        size: 11,
                        color: _hover || widget.active || tab.dirty
                            ? p.textPrimary
                            : Colors.transparent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _menuRow(IconData icon, String label, GlassPalette p) => Row(
        children: [
          Icon(icon, size: 15, color: p.textPrimary),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: p.textPrimary,
              fontFamily: 'KodeMono',
            ),
          ),
        ],
      );
}
