import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/advanced_section_widget.dart';
import './widgets/footer_section_widget.dart';
import './widgets/help_section_widget.dart';
import './widgets/notification_section_widget.dart';
import './widgets/profile_section_widget.dart';
import './widgets/security_section_widget.dart';
import './widgets/theme_toggle_widget.dart';

class AccountSettings extends StatefulWidget {
  const AccountSettings({super.key});

  @override
  State<AccountSettings> createState() => _AccountSettingsState();
}

class _AccountSettingsState extends State<AccountSettings> {
  // User profile data - will be loaded from SharedPreferences
  Map<String, dynamic> userProfile = {
    'userId': 'USR-2024-001',
    'name': 'User',
    'email': 'user@corfa.app',
    'avatar':
        'https://images.unsplash.com/photo-1494790108755-2616b612b786?fm=jpg&q=60&w=400&ixlib=rb-4.0.3',
    'department': 'Engineering',
    'role': 'Senior Developer',
  };

  // Mock security settings
  Map<String, dynamic> securitySettings = {
    'biometricEnabled': true,
    'availableBiometrics': ['Face ID', 'Touch ID'],
    'autoLockTime': '5 minutes',
    'emergencyLockEnabled': true,
    'passwordLastChanged': '2024-07-15',
  };

  // Mock notification settings
  Map<String, dynamic> notificationSettings = {
    'pushEnabled': true,
    'soundType': 'Default',
    'vibrationPattern': 'Default',
    'doNotDisturbEnabled': false,
    'doNotDisturbSchedule': '22:00 - 07:00',
  };

  // Mock advanced settings
  Map<String, dynamic> advancedSettings = {
    'webhookUrl': 'https://api.company.com/auth/webhook',
    'webhookSecret': '••••••••••••••••',
    'serverUrl': 'https://auth.company.com',
    'serverPort': 443,
    'lastBackup': '2024-08-20',
    'dataRetentionDays': 90,
  };

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  /// Load user profile data from SharedPreferences
  void _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('last_login_email') ?? 'user@corfa.app';
    
    if (mounted) {
      setState(() {
        userProfile['email'] = savedEmail;
        // Extract name from email (part before @)
        final namePart = savedEmail.split('@')[0];
        userProfile['name'] = namePart.split('.').map((word) => 
          word[0].toUpperCase() + word.substring(1)).join(' ');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar.settings(context: context),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom + 56, // Account for bottom nav bar
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 2.h),

              // Profile Section
              ProfileSectionWidget(
                userProfile: userProfile,
                onEditProfile: _handleEditProfile,
              ),

              // Security Section
              SecuritySectionWidget(
                securitySettings: securitySettings,
                onSettingChanged: _handleSecuritySettingChanged,
              ),

              // Notification Section
              NotificationSectionWidget(
                notificationSettings: notificationSettings,
                onSettingChanged: _handleNotificationSettingChanged,
              ),

              // Theme Section
              const ThemeToggleWidget(),

              // Advanced Section
              AdvancedSectionWidget(
                advancedSettings: advancedSettings,
                onSettingChanged: _handleAdvancedSettingChanged,
              ),

              // Help Section
              const HelpSectionWidget(),

              // Footer Section with Sign Out
              FooterSectionWidget(
                onSignOut: _handleSignOut,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomBar.accountSettings(
        onTap: _handleBottomNavTap,
      ),
    );
  }

  void _handleEditProfile() {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (context) => _buildEditProfileDialog(),
    );
  }

  Widget _buildEditProfileDialog() {
    final nameController =
        TextEditingController(text: userProfile['name'] as String);
    final emailController =
        TextEditingController(text: userProfile['email'] as String);

    return AlertDialog(
      title: const Text('Edit Profile'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 8.w,
            backgroundImage: NetworkImage(userProfile['avatar'] as String),
            child: Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: CustomIconWidget(
                    iconName: 'camera_alt',
                    color: Colors.white,
                    size: 16,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('Camera functionality would open here')),
                    );
                  },
                ),
              ),
            ),
          ),
          SizedBox(height: 3.h),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 2.h),
          TextField(
            controller: emailController,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            setState(() {
              userProfile['name'] = nameController.text;
              userProfile['email'] = emailController.text;
            });
            
            // Save email to SharedPreferences
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('last_login_email', emailController.text);
            
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Profile updated successfully'),
                backgroundColor: AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light),
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }

  void _handleSecuritySettingChanged(String key, dynamic value) {
    HapticFeedback.lightImpact();
    setState(() {
      securitySettings[key] = value;
    });

    // Show confirmation for critical security changes
    if (key == 'biometricEnabled' || key == 'autoLockTime') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Security setting updated: $key'),
          backgroundColor: AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light),
        ),
      );
    }
  }

  void _handleNotificationSettingChanged(String key, dynamic value) {
    HapticFeedback.lightImpact();
    setState(() {
      notificationSettings[key] = value;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Notification setting updated'),
        backgroundColor: AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light),
      ),
    );
  }

  void _handleAdvancedSettingChanged(String key, dynamic value) {
    HapticFeedback.lightImpact();
    setState(() {
      advancedSettings[key] = value;
    });

    // Show confirmation for advanced changes
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Advanced setting updated'),
        backgroundColor: AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light),
      ),
    );
  }

  void _handleSignOut() {
    HapticFeedback.mediumImpact();

    // Simulate sign out process
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: 2.h),
            const Text('Signing out...'),
          ],
        ),
      ),
    );

    // Simulate sign out delay
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context); // Close loading dialog
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login-screen',
        (route) => false,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Successfully signed out'),
          backgroundColor: AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light),
        ),
      );
    });
  }

  void _handleBottomNavTap(int index) {
    HapticFeedback.lightImpact();

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/dashboard');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/authentication-request');
        break;
      case 2:
        // Already on account settings - do nothing
        break;
    }
  }
}
