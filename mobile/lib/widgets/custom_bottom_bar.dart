import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Custom Bottom Navigation Bar implementing secure minimalism design
/// Provides primary navigation for the multi-factor authentication app
class CustomBottomBar extends StatelessWidget {
  /// Current selected index
  final int currentIndex;

  /// Callback when a tab is tapped
  final ValueChanged<int>? onTap;

  /// Whether to show labels (defaults to true)
  final bool showLabels;

  /// Custom background color
  final Color? backgroundColor;

  /// Custom selected item color
  final Color? selectedItemColor;

  /// Custom unselected item color
  final Color? unselectedItemColor;

  /// Elevation of the bottom bar
  final double elevation;

  const CustomBottomBar({
    super.key,
    required this.currentIndex,
    this.onTap,
    this.showLabels = true,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.elevation = 8.0,
  });

  /// Navigation items configuration for the authentication app
  static const List<_NavigationItem> _navigationItems = [
    _NavigationItem(
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      label: 'Dashboard',
      route: '/dashboard',
    ),
    _NavigationItem(
      icon: Icons.security_outlined,
      selectedIcon: Icons.security,
      label: 'Requests',
      route: '/authentication-request',
    ),
    _NavigationItem(
      icon: Icons.account_circle_outlined,
      selectedIcon: Icons.account_circle,
      label: 'Account',
      route: '/account-settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withAlpha(26),
            blurRadius: elevation,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex.clamp(0, _navigationItems.length - 1),
        onTap: (index) => _handleTap(context, index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: backgroundColor ?? colorScheme.surface,
        selectedItemColor: selectedItemColor ?? colorScheme.primary,
        unselectedItemColor:
            unselectedItemColor ?? colorScheme.onSurfaceVariant,
        elevation: elevation,
        showSelectedLabels: showLabels,
        showUnselectedLabels: showLabels,

        // Typography configuration
        selectedLabelStyle: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w400,
          fontSize: 12,
        ),

        // Icon configuration
        selectedIconTheme: IconThemeData(
          size: 24,
          color: selectedItemColor ?? colorScheme.primary,
        ),
        unselectedIconTheme: IconThemeData(
          size: 24,
          color: unselectedItemColor ?? colorScheme.onSurfaceVariant,
        ),

        items: _navigationItems.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final isSelected = currentIndex == index;

          return BottomNavigationBarItem(
            icon: _buildIcon(item.icon, isSelected: false),
            activeIcon: _buildIcon(item.selectedIcon, isSelected: true),
            label: item.label,
            tooltip: item.label,
          );
        }).toList(),
      ),
    );
  }

  /// Builds an icon with proper padding and visual feedback
  Widget _buildIcon(IconData iconData, {required bool isSelected}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Icon(
        iconData,
        size: 24,
      ),
    );
  }

  /// Handles tab tap with haptic feedback and navigation
  void _handleTap(BuildContext context, int index) {
    if (index < 0 || index >= _navigationItems.length) return;

    // Provide haptic feedback
    HapticFeedback.lightImpact();

    // Call the provided onTap callback
    onTap?.call(index);

    // Navigate to the selected route if different from current
    if (index != currentIndex) {
      final route = _navigationItems[index].route;
      _navigateToRoute(context, route, index);
    }
  }

  /// Navigates to the specified route with appropriate transition
  void _navigateToRoute(BuildContext context, String route, int index) {
    final currentRoute = ModalRoute.of(context)?.settings.name;

    // Don't navigate if already on the target route
    if (currentRoute == route) return;

    // Use different navigation strategies based on the target
    switch (route) {
      case '/dashboard':
        Navigator.pushNamedAndRemoveUntil(
          context,
          route,
          (route) => false,
        );
        break;
      case '/authentication-request':
      case '/account-settings':
        Navigator.pushReplacementNamed(context, route);
        break;
      default:
        Navigator.pushNamed(context, route);
    }
  }

  /// Factory constructor for dashboard bottom bar
  factory CustomBottomBar.dashboard({
    Key? key,
    ValueChanged<int>? onTap,
  }) {
    return CustomBottomBar(
      key: key,
      currentIndex: 0,
      onTap: onTap,
    );
  }

  /// Factory constructor for authentication requests bottom bar
  factory CustomBottomBar.authRequests({
    Key? key,
    ValueChanged<int>? onTap,
  }) {
    return CustomBottomBar(
      key: key,
      currentIndex: 1,
      onTap: onTap,
    );
  }

  /// Factory constructor for account settings bottom bar
  factory CustomBottomBar.accountSettings({
    Key? key,
    ValueChanged<int>? onTap,
  }) {
    return CustomBottomBar(
      key: key,
      currentIndex: 2,
      onTap: onTap,
    );
  }

  /// Gets the current route based on index
  static String getRouteForIndex(int index) {
    if (index < 0 || index >= _navigationItems.length) {
      return '/dashboard';
    }
    return _navigationItems[index].route;
  }

  /// Gets the index for a given route
  static int getIndexForRoute(String route) {
    for (int i = 0; i < _navigationItems.length; i++) {
      if (_navigationItems[i].route == route) {
        return i;
      }
    }
    return 0; // Default to dashboard
  }

  /// Gets the total number of navigation items
  static int get itemCount => _navigationItems.length;
}

/// Internal class to represent navigation items
class _NavigationItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String route;

  const _NavigationItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.route,
  });
}
