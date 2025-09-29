import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Custom AppBar widget implementing secure minimalism design
/// Provides consistent navigation and branding across the authentication app
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// The title to display in the app bar
  final String title;

  /// Whether to show the back button (defaults to true when there's a previous route)
  final bool showBackButton;

  /// Custom leading widget (overrides back button if provided)
  final Widget? leading;

  /// List of action widgets to display on the right side
  final List<Widget>? actions;

  /// Whether to center the title (defaults to true for security apps)
  final bool centerTitle;

  /// Custom background color (uses theme primary if not provided)
  final Color? backgroundColor;

  /// Custom foreground color (uses theme onPrimary if not provided)
  final Color? foregroundColor;

  /// Elevation of the app bar (defaults to 2.0 for subtle depth)
  final double elevation;

  /// Whether to show a bottom border for additional separation
  final bool showBottomBorder;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.leading,
    this.actions,
    this.centerTitle = true,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation = 2.0,
    this.showBottomBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Determine if we should show back button
    final bool canPop = Navigator.of(context).canPop();
    final bool shouldShowBack = showBackButton && canPop && leading == null;

    return AppBar(
      title: Text(
        title,
        style: theme.textTheme.titleLarge?.copyWith(
          color: foregroundColor ?? colorScheme.onPrimary,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
        ),
      ),
      centerTitle: centerTitle,
      backgroundColor: backgroundColor ?? colorScheme.primary,
      foregroundColor: foregroundColor ?? colorScheme.onPrimary,
      elevation: elevation,
      shadowColor: colorScheme.shadow,

      // Leading widget configuration
      leading: leading ?? (shouldShowBack ? _buildBackButton(context) : null),
      automaticallyImplyLeading: shouldShowBack,

      // Actions configuration
      actions: actions,

      // System UI overlay style for status bar
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: _getStatusBarIconBrightness(context),
        statusBarBrightness: _getStatusBarBrightness(context),
      ),

      // Bottom border if requested
      bottom: showBottomBorder ? _buildBottomBorder(context) : null,
    );
  }

  /// Builds a custom back button with haptic feedback
  Widget _buildBackButton(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios_new),
      onPressed: () {
        HapticFeedback.lightImpact();
        Navigator.of(context).pop();
      },
      tooltip: 'Back',
      splashRadius: 20,
    );
  }

  /// Builds a subtle bottom border for additional separation
  PreferredSize _buildBottomBorder(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return PreferredSize(
      preferredSize: const Size.fromHeight(1.0),
      child: Container(
        height: 1.0,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: colorScheme.outline.withAlpha(51),
              width: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  /// Determines status bar icon brightness based on app bar background
  Brightness _getStatusBarIconBrightness(BuildContext context) {
    final theme = Theme.of(context);
    final appBarColor = backgroundColor ?? theme.colorScheme.primary;

    // Calculate luminance to determine if we need light or dark icons
    final luminance = appBarColor.computeLuminance();
    return luminance > 0.5 ? Brightness.dark : Brightness.light;
  }

  /// Determines status bar brightness for iOS
  Brightness _getStatusBarBrightness(BuildContext context) {
    final theme = Theme.of(context);
    final appBarColor = backgroundColor ?? theme.colorScheme.primary;

    // Calculate luminance to determine status bar brightness
    final luminance = appBarColor.computeLuminance();
    return luminance > 0.5 ? Brightness.light : Brightness.dark;
  }

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (showBottomBorder ? 1.0 : 0.0),
      );

  /// Factory constructor for dashboard app bar with specific actions
  factory CustomAppBar.dashboard({
    Key? key,
    required BuildContext context,
  }) {
    return CustomAppBar(
      key: key,
      title: 'SecureAuth',
      showBackButton: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {
            HapticFeedback.lightImpact();
            // Handle notifications
          },
          tooltip: 'Notifications',
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.pushNamed(context, '/account-settings');
          },
          tooltip: 'Settings',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  /// Factory constructor for authentication request app bar
  factory CustomAppBar.authRequest({
    Key? key,
    required BuildContext context,
  }) {
    return CustomAppBar(
      key: key,
      title: 'Authentication Request',
      actions: [
        IconButton(
          icon: const Icon(Icons.info_outline),
          onPressed: () {
            HapticFeedback.lightImpact();
            _showAuthInfo(context);
          },
          tooltip: 'Request Info',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  /// Factory constructor for settings app bar
  factory CustomAppBar.settings({
    Key? key,
    required BuildContext context,
  }) {
    return CustomAppBar(
      key: key,
      title: 'Account Settings',
      actions: [
        IconButton(
          icon: const Icon(Icons.help_outline),
          onPressed: () {
            HapticFeedback.lightImpact();
            _showHelp(context);
          },
          tooltip: 'Help',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  /// Shows authentication request information dialog
  static void _showAuthInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Authentication Request'),
        content: const Text(
          'This request requires your approval to grant access to secure resources. '
          'Please verify the request details before proceeding.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  /// Shows help information dialog
  static void _showHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Support'),
        content: const Text(
          'For assistance with your account settings or security features, '
          'please contact your system administrator or IT support team.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
