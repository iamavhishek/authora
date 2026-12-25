import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Lets a top-level screen hide the navigation while it shows a sub-step
/// (for example the import review), so the bar appears on top-level pages only.
final ValueNotifier<bool> appNavigationVisible = ValueNotifier(true);

/// Top-level navigation frame: a bottom [NavigationBar] on compact widths and
/// a [NavigationRail] from the medium breakpoint up.
///
/// Three destinations, one per intent: use codes, protect against losing them,
/// change how the app behaves. Tags are a filter on Codes, not a place.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _select(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destinations = [
      (icon: LucideIcons.keyRound, label: l10n.navCodes),
      (icon: LucideIcons.databaseBackup, label: l10n.navBackup),
      (icon: LucideIcons.settings, label: l10n.settingsTitle),
    ];
    // Back from another tab returns to Codes; only Codes leaves the app.
    return PopScope(
      canPop: navigationShell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(0);
      },
      child: ValueListenableBuilder<bool>(
        valueListenable: appNavigationVisible,
        builder: (context, visible, _) =>
            _frame(context, destinations, showNavigation: visible),
      ),
    );
  }

  Widget _frame(
    BuildContext context,
    List<({IconData icon, String label})> destinations, {
    required bool showNavigation,
  }) {
    final wide = !context.isCompact;
    if (wide && showNavigation) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              child: NavigationRail(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: _select,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final d in destinations)
                    NavigationRailDestination(
                      icon: Icon(d.icon),
                      label: Text(d.label),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }
    if (!showNavigation) return Scaffold(body: navigationShell);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.colors.border)),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _select,
          destinations: [
            for (final d in destinations)
              NavigationDestination(icon: Icon(d.icon), label: d.label),
          ],
        ),
      ),
    );
  }
}
