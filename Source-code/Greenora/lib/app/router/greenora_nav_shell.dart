import 'package:go_router/go_router.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Persistent 5-tab bottom navigation shell for Greenora.
///
/// Uses [StatefulNavigationShell] (backed by an indexed stack) so every tab
/// keeps its own navigator stack, scroll position, and widget state when
/// switching between tabs.
class GreenoraNavShell extends StatelessWidget {
  const GreenoraNavShell({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  static const List<_NavTabItem> _tabs = [
    _NavTabItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      tooltip: 'Home',
    ),
    _NavTabItem(
      label: 'Explore',
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore_rounded,
      tooltip: 'Explore plants and eco spaces',
    ),
    _NavTabItem(
      label: 'Community',
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups_rounded,
      tooltip: 'Community stories and swaps',
    ),
    _NavTabItem(
      label: 'Learn',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book_rounded,
      tooltip: 'Learn care guides and tips',
    ),
    _NavTabItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      tooltip: 'Profile and settings',
    ),
  ];

  void _onTabSelected(int index) {
    navigationShell.goBranch(
      index,
      // Re-tapping the active tab pops back to that branch's root screen.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final semanticColors = context.appColors;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: semanticColors.cardBorder,
              width: AppElevation.borderWidth,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _onTabSelected,
          destinations: [
            for (final tab in _tabs)
              NavigationDestination(
                icon: Icon(tab.icon, size: AppIconSize.md),
                selectedIcon: Icon(tab.selectedIcon, size: AppIconSize.md),
                label: tab.label,
                tooltip: tab.tooltip,
              ),
          ],
        ),
      ),
    );
  }
}

class _NavTabItem {
  const _NavTabItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.tooltip,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String tooltip;
}
