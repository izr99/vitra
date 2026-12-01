import 'package:flutter/material.dart';

import '../../core/glass.dart';
import '../../l10n/app_localizations.dart';
import '../../state/tabs_state.dart';

/// Píldora segmentada para los modos de vista (continuo/una/dos páginas).
class ViewModePill extends StatelessWidget {
  const ViewModePill({super.key, required this.tabsState});

  final TabsState tabsState;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GlassSegmented<ViewMode>(
      selected: tabsState.viewMode,
      onChanged: tabsState.setViewMode,
      segments: [
        (ViewMode.singlePage, AppIcons.viewSingle, l10n.viewSinglePage),
        (ViewMode.twoPages, AppIcons.viewTwo, l10n.viewTwoPages),
        (ViewMode.continuous, AppIcons.viewContinuous, l10n.viewContinuous),
      ],
    );
  }
}
