import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/glass.dart';
import '../../engine/thumbnail_cache.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/open_requests.dart';
import '../../state/tabs_state.dart';

/// Pantalla de inicio minimalista sobre vidrio transparente mate:
/// - Izquierda: zona de arrastre con un único botón `Abrir PDF…`.
/// - Derecha: lista limpia de archivos recientes.
/// Sin textos decorativos ni botones duplicados.
class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    required this.appState,
    required this.tabsState,
  });

  final AppState appState;
  final TabsState tabsState;

  static Future<void> openFileDialog(
      BuildContext context, TabsState tabsState) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (file?.path != null) {
      OpenRequests.emit([file!.path!]);
    }
  }

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        final recents = widget.appState.recents;
        void onBrowse() => HomeView.openFileDialog(context, widget.tabsState);

        return Padding(
          padding: const EdgeInsets.all(22),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 660;
              if (!wide) {
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 260,
                        child: _DropZoneCard(
                          palette: p,
                          l10n: l10n,
                          onBrowse: onBrowse,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 360,
                        child: _RecentsPanel(
                          recents: recents,
                          appState: widget.appState,
                          tabsState: widget.tabsState,
                          palette: p,
                          l10n: l10n,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 38,
                    child: _DropZoneCard(
                      palette: p,
                      l10n: l10n,
                      onBrowse: onBrowse,
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    flex: 62,
                    child: _RecentsPanel(
                      recents: recents,
                      appState: widget.appState,
                      tabsState: widget.tabsState,
                      palette: p,
                      l10n: l10n,
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// Tarjeta izquierda neutra transparente mate con el único botón `Abrir PDF…`.
class _DropZoneCard extends StatefulWidget {
  const _DropZoneCard({
    required this.palette,
    required this.l10n,
    required this.onBrowse,
  });

  final GlassPalette palette;
  final AppLocalizations l10n;
  final VoidCallback onBrowse;

  @override
  State<_DropZoneCard> createState() => _DropZoneCardState();
}

class _DropZoneCardState extends State<_DropZoneCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final dark = p.isDark;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onBrowse,
        child: AnimatedContainer(
          duration: GlassMotion.fast,
          curve: GlassMotion.emphasized,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GlassRadius.panel),
            color: dark
                ? Colors.white.withValues(alpha: _hover ? 0.05 : 0.02)
                : Colors.white.withValues(alpha: _hover ? 0.22 : 0.12),
            border: Border.all(
              color: dark
                  ? Colors.white.withValues(alpha: _hover ? 0.26 : 0.14)
                  : GlassColors.ink.withValues(alpha: _hover ? 0.20 : 0.12),
              width: 1,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dark
                        ? Colors.white.withValues(alpha: 0.09)
                        : Colors.black.withValues(alpha: 0.06),
                    border: Border.all(
                      color: dark
                          ? Colors.white.withValues(alpha: 0.20)
                          : Colors.black.withValues(alpha: 0.10),
                    ),
                  ),
                  child: Icon(
                    AppIcons.file,
                    size: 24,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  widget.l10n.homeDropTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: p.textPrimary,
                    fontFamily: 'KodeMono',
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.l10n.homeDropSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: p.textSecondary,
                    fontFamily: 'KodeMono',
                  ),
                ),
                const SizedBox(height: 22),
                PrimaryButton(
                  label: widget.l10n.homeBrowseFiles,
                  icon: AppIcons.open,
                  onPressed: widget.onBrowse,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Panel derecho neutro transparente mate reservado solo a recientes.
class _RecentsPanel extends StatelessWidget {
  const _RecentsPanel({
    required this.recents,
    required this.appState,
    required this.tabsState,
    required this.palette,
    required this.l10n,
  });

  final List<RecentEntry> recents;
  final AppState appState;
  final TabsState tabsState;
  final GlassPalette palette;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final dark = p.isDark;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(GlassRadius.panel),
        color: dark
            ? Colors.black.withValues(alpha: 0.04)
            : Colors.white.withValues(alpha: 0.10),
        border: Border.all(
          color: dark
              ? Colors.white.withValues(alpha: 0.14)
              : GlassColors.ink.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(AppIcons.clock, size: 14, color: p.textSecondary),
              const SizedBox(width: 8),
              Text(
                l10n.homeRecent,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: p.textPrimary,
                  fontFamily: 'KodeMono',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: recents.isNotEmpty
                ? LayoutBuilder(
                    builder: (context, c) {
                      const minCard = 158.0;
                      final cols =
                          (c.maxWidth / (minCard + 12)).floor().clamp(1, 4);
                      return SingleChildScrollView(
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            for (final r in recents)
                              SizedBox(
                                width: (c.maxWidth - (cols - 1) * 12) / cols,
                                child: RecentCard(
                                  entry: r,
                                  appState: appState,
                                  tabsState: tabsState,
                                  palette: p,
                                  l10n: l10n,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  )
                : Center(
                    child: Text(
                      l10n.homeNoRecents,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: p.textSecondary,
                        fontFamily: 'KodeMono',
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class RecentCard extends StatefulWidget {
  const RecentCard({
    super.key,
    required this.entry,
    required this.appState,
    required this.tabsState,
    required this.palette,
    required this.l10n,
  });

  final RecentEntry entry;
  final AppState appState;
  final TabsState tabsState;
  final GlassPalette palette;
  final AppLocalizations l10n;

  @override
  State<RecentCard> createState() => _RecentCardState();
}

class _RecentCardState extends State<RecentCard> {
  bool _hover = false;
  late Future<File?> _thumbFuture;

  @override
  void initState() {
    super.initState();
    _thumbFuture =
        RecentThumbnailCache.instance.getThumbnail(widget.entry.path);
  }

  @override
  void didUpdateWidget(covariant RecentCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entry.path != widget.entry.path) {
      _thumbFuture =
          RecentThumbnailCache.instance.getThumbnail(widget.entry.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final dark = p.isDark;
    final l10n = widget.l10n;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () => OpenRequests.emit([widget.entry.path]),
        child: AnimatedContainer(
          duration: GlassMotion.fast,
          curve: GlassMotion.emphasized,
          decoration: BoxDecoration(
            color: dark
                ? Colors.white.withValues(alpha: _hover ? 0.12 : 0.06)
                : Colors.white.withValues(alpha: _hover ? 0.62 : 0.42),
            borderRadius: BorderRadius.circular(GlassRadius.card),
            border: Border.all(
              color: dark
                  ? Colors.white.withValues(alpha: _hover ? 0.34 : 0.16)
                  : Colors.black.withValues(alpha: _hover ? 0.18 : 0.09),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 0.90,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(GlassRadius.card - 1),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: FutureBuilder<File?>(
                          future: _thumbFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState !=
                                ConnectionState.done) {
                              return Center(
                                child: Icon(AppIcons.file,
                                    size: 24, color: p.textSecondary),
                              );
                            }
                            final thumb = snapshot.data;
                            if (thumb == null || !thumb.existsSync()) {
                              final missing =
                                  !File(widget.entry.path).existsSync();
                              return Center(
                                child: Icon(
                                  missing ? AppIcons.alert : AppIcons.file,
                                  size: missing ? 22 : 24,
                                  color: missing ? p.danger : p.textSecondary,
                                ),
                              );
                            }
                            return Center(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  boxShadow: [
                                    BoxShadow(
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                      color:
                                          Colors.black.withValues(alpha: 0.22),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: Image.file(
                                    thumb,
                                    cacheWidth: 260,
                                    fit: BoxFit.contain,
                                    filterQuality: FilterQuality.medium,
                                    errorBuilder: (_, _, _) => Icon(
                                      AppIcons.file,
                                      size: 24,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    if (_hover)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: JetCircleButton(
                          icon: AppIcons.close,
                          tooltip: l10n.recentRemove,
                          size: 24,
                          iconSize: 12,
                          onPressed: () {
                            widget.appState.removeRecent(widget.entry.path);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: p.textPrimary,
                        fontFamily: 'KodeMono',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.recentLastPage(widget.entry.lastPage),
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
        ),
      ),
    );
  }
}
