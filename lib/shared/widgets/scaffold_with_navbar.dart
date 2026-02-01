import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme/app_theme.dart'; // Import AppTheme for colors

class ScaffoldWithNavBar extends StatelessWidget {
  final Widget navigationShell;

  const ScaffoldWithNavBar({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    // This is a placeholder, as MainScaffoldWithNavBar is now the actual shell builder
    return navigationShell;
  }
}

class MainScaffoldWithNavBar extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainScaffoldWithNavBar({
    super.key,
    required this.navigationShell,
  });

  void _onTap(int index) {
    // Check if the tapped index is for the "Add" button placeholder
    // In our case, the FAB handles 'Add', so indices 0,1,2,3 are for Home, Collections, Cards, Profile
    // The design effectively implies a 5-item visual bar, but the middle is a FAB.
    // So if the index == 2 (middle position) we do nothing or handle FAB click.
    if (index == navigationShell.currentIndex) {
      // If tapping the currently selected tab, pop to root of that branch
      navigationShell.goBranch(
        index,
        initialLocation: true, // Pop to root
      );
    } else {
      navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Define the tab items in visual RTL order for the BottomAppBar
    // Home (الرئيسية), Collections (مجموعاتي), ADD, My Cards (بطاقاتي), Profile (الملف)
    final List<Map<String, dynamic>> tabs = [
      {
        'label': 'الرئيسية',
        'icon': Icons.home_rounded,
        'selectedIcon': Icons.home_rounded,
        'path': '/'
      },
      {
        'label': 'مجموعاتي',
        'icon': Icons.grid_view_rounded,
        'selectedIcon': Icons.grid_view_rounded,
        'path': '/collections'
      },
      // The FAB will be in the middle, so these are actually branches 0, 1, 2, 3
      {
        'label': 'بطاقاتي',
        'icon': Icons.layers_outlined,
        'selectedIcon': Icons.layers_rounded,
        'path': '/my-cards'
      },
      {
        'label': 'الملف',
        'icon': Icons.person_outline_rounded,
        'selectedIcon': Icons.person_rounded,
        'path': '/profile'
      },
    ];

    // Determine the current index for the actual Nav Bar items (excluding FAB)
    final currentPath = GoRouterState.of(context).matchedLocation;
    int currentNavBarIndex = 0;
    if (currentPath.startsWith('/collections')) {
      currentNavBarIndex = 1;
    } else if (currentPath.startsWith('/my-cards')) {
      currentNavBarIndex = 2;
    } else if (currentPath.startsWith('/profile')) {
      currentNavBarIndex = 3;
    }

    return Scaffold(
      body: navigationShell,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            context.goNamed('addContent'), // Navigate to Add Content Screen
        backgroundColor: const Color(0xFF0D47A1), // Deep Blue to match design
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 10.0,
        color: Theme.of(context).bottomAppBarTheme.color ??
            Theme.of(context).colorScheme.surface,
        surfaceTintColor: Theme.of(context).bottomAppBarTheme.surfaceTintColor,
        elevation: 10,
        shadowColor: Colors.black.withOpacity(0.2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Home and Collections on the right in RTL
            Expanded(
                child: _buildNavItem(context, 0, tabs[0], currentNavBarIndex)),
            Expanded(
                child: _buildNavItem(context, 1, tabs[1], currentNavBarIndex)),
            const SizedBox(width: 48), // Space for FAB
            // My Cards and Profile on the left in RTL
            Expanded(
                child: _buildNavItem(context, 2, tabs[2], currentNavBarIndex)),
            Expanded(
                child: _buildNavItem(context, 3, tabs[3], currentNavBarIndex)),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index,
      Map<String, dynamic> item, int currentNavBarIndex) {
    final isSelected = index == currentNavBarIndex;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // In dark mode, unselected items should be light grey, not faded
    // Color Logic:
    // Dark Mode: Active = White, Inactive = White70
    // Light Mode: Active = Primary, Inactive = Grey
    Color color;
    if (isDark) {
      color = isSelected ? Colors.white : Colors.white.withOpacity(0.7);
    } else {
      color = isSelected
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).colorScheme.onSurface.withOpacity(0.5);
    }

    return InkWell(
      onTap: () {
        // Find the index of the corresponding GoRouter branch
        final goRouterIndex = _getGoRouterBranchIndex(item['path'] as String);
        if (goRouterIndex != -1) {
          _onTap(goRouterIndex);
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected
                  ? (item['selectedIcon'] as IconData)
                  : (item['icon'] as IconData),
              color: color,
              size: 22,
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item['label'] as String,
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  color: color,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper to map tab path to GoRouter branch index
  int _getGoRouterBranchIndex(String path) {
    switch (path) {
      case '/':
        return 0; // Home
      case '/collections':
        return 1; // Collections
      case '/my-cards':
        return 2; // My Cards
      case '/profile':
        return 3; // Profile
      default:
        return -1;
    }
  }
}
