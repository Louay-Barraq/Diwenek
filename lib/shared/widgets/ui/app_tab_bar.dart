import 'package:flutter/material.dart';

import '../../../config/theme/theme_context.dart';

class AppTabItem {
  const AppTabItem({required this.label, required this.icon, required this.selectedIcon});
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Bottom tab bar: icon over label, filled icon when selected, hairline top.
class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.items, required this.currentIndex, required this.onTap});

  final List<AppTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.background.withValues(alpha: 0.96),
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == currentIndex,
                    button: true,
                    label: items[i].label,
                    excludeSemantics: true,
                    child: InkResponse(
                      onTap: () => onTap(i),
                      radius: 32,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            i == currentIndex ? items[i].selectedIcon : items[i].icon,
                            size: 26,
                            color: i == currentIndex ? c.accent : c.textSecondary,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            items[i].label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: i == currentIndex ? FontWeight.w700 : FontWeight.w600,
                              color: i == currentIndex ? c.accent : c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
