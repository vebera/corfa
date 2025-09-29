import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_export.dart';
import '../../core/auto_lock_service.dart';
import './widgets/emergency_lock_button_widget.dart';
import './widgets/emergency_lock_full_screen_modal.dart';
import './widgets/empty_state_widget.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  int _currentTabIndex = 0;
  bool _showEmergencyLockIcon = true;



  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {
          _currentTabIndex = _tabController.index;
        });
      }
    });
    _loadEmergencyLockPreference();
    _startAutoLockTimer();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadEmergencyLockPreference() async {
    final prefs = await SharedPreferences.getInstance();
    final showIcon = prefs.getBool('show_emergency_lock_icon') ?? true;
    if (mounted) {
      setState(() {
        _showEmergencyLockIcon = showIcon;
      });
    }
  }

  Future<void> _toggleEmergencyLockIcon(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('show_emergency_lock_icon', value);
    setState(() {
      _showEmergencyLockIcon = value;
    });
  }

  void _startAutoLockTimer() {
    // Start auto-lock timer when dashboard loads
    AutoLockService.instance.startTimer();
  }


  Future<void> _handleRefresh() async {
    HapticFeedback.lightImpact();
    setState(() => _isLoading = true);

    // Simulate network request
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Activity updated successfully'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }



  Widget _buildActivityDetailsSheet(
    Map<String, dynamic> activity,
    ScrollController scrollController,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(6.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 12.w,
              height: 4,
              decoration: BoxDecoration(
                color:
                    theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          SizedBox(height: 3.h),

          // Title
          Text(
            'Authentication Details',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 3.h),

          // Details
          Expanded(
            child: ListView(
              controller: scrollController,
              children: [
                _buildDetailRow('Service', activity['service'] as String),
                _buildDetailRow('Device', activity['device'] as String),
                _buildDetailRow('Status', activity['status'] as String),
                _buildDetailRow('Location', activity['location'] as String),
                _buildDetailRow('Timestamp',
                    _formatDetailTimestamp(activity['timestamp'] as DateTime)),
                _buildDetailRow('Request ID', '#${activity['id']}'),
                SizedBox(height: 3.h),

                // Security Information
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'security',
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Security Information',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'This authentication request was processed using multi-factor verification. The request origin has been validated against known device fingerprints.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 25.w,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityActionsSheet(Map<String, dynamic> activity) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(6.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 12.w,
              height: 4,
              decoration: BoxDecoration(
                color:
                    theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          SizedBox(height: 3.h),

          // Title
          Text(
            'Quick Actions',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 3.h),

          // Actions
          ListTile(
            leading: CustomIconWidget(
              iconName: 'block',
              color: theme.colorScheme.error,
              size: 24,
            ),
            title: const Text('Block Service'),
            subtitle: const Text('Prevent future requests from this service'),
            onTap: () {
              Navigator.pop(context);
              _showBlockServiceDialog(activity['service'] as String);
            },
          ),
          ListTile(
            leading: CustomIconWidget(
              iconName: 'report',
              color: AppTheme.getWarningColor(
                  theme.brightness == Brightness.light),
              size: 24,
            ),
            title: const Text('Report Suspicious'),
            subtitle: const Text('Flag this request for security review'),
            onTap: () {
              Navigator.pop(context);
              _showReportDialog(activity);
            },
          ),
          ListTile(
            leading: CustomIconWidget(
              iconName: 'delete',
              color: theme.colorScheme.error,
              size: 24,
            ),
            title: const Text('Delete Activity'),
            subtitle: const Text('Remove this activity from history'),
            onTap: () {
              Navigator.pop(context);
              _showDeleteConfirmation(activity);
            },
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  void _showBlockServiceDialog(String service) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Block Service'),
        content: Text(
            'Are you sure you want to block all future authentication requests from $service?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$service has been blocked')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Block'),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(Map<String, dynamic> activity) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Suspicious Activity'),
        content: Text(
          'This will report the authentication request from ${activity['service']} to your security team for review.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report submitted successfully')),
              );
            },
            child: const Text('Report'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(Map<String, dynamic> activity) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Activity'),
        content: Text(
          'Are you sure you want to delete this activity from your history? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Activity deletion removed
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _handleEmergencyLock() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => 
            EmergencyLockFullScreenModal(
          onConfirm: () {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Emergency lock activated. Contact your administrator.'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 5),
              ),
            );
          },
          onCancel: () => Navigator.of(context).pop(),
        ),
        transitionDuration: const Duration(milliseconds: 300),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, 1.0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              )),
              child: child,
            ),
          );
        },
        barrierDismissible: false,
        opaque: true,
      ),
    );
  }

  String _formatDetailTimestamp(DateTime timestamp) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final month = months[timestamp.month - 1];
    final day = timestamp.day.toString().padLeft(2, '0');
    final year = timestamp.year;
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');

    return '$day $month $year at $hour:$minute';
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pendingCount = 0; // No recent activities

    return Scaffold(
      appBar: AppBar(
        title: const Text('CorFA'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'notifications',
              color: theme.colorScheme.onPrimary,
              size: 24,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pushNamed(context, '/authentication-request');
            },
          ),
          SizedBox(width: 2.w),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.shadow.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: TabBar(
              controller: _tabController,
              indicatorColor: theme.colorScheme.primary,
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: theme.colorScheme.primary,
              unselectedLabelColor: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
              labelStyle: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
              unselectedLabelStyle: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
                letterSpacing: 0.3,
              ),
              tabs: const [
                Tab(
                  icon: Icon(Icons.dashboard_rounded, size: 20),
                  text: 'Dashboard',
                ),
                Tab(
                  icon: Icon(Icons.history_rounded, size: 20),
                  text: 'History',
                ),
                Tab(
                  icon: Icon(Icons.settings_rounded, size: 20),
                  text: 'Settings',
                ),
              ],
            ),
          ),
        ),
      ),
      body: GestureDetector(
        onTap: () {
          // Reset auto-lock timer on user interaction
          AutoLockService.instance.resetTimer();
        },
        onPanStart: (_) {
          // Reset auto-lock timer on user interaction
          AutoLockService.instance.resetTimer();
        },
        child: Stack(
          children: [
            TabBarView(
            controller: _tabController,
            children: [
              // Dashboard Tab
              RefreshIndicator(
                onRefresh: _handleRefresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).padding.bottom + 56, // Account for bottom nav bar
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 2.h),

                      // Business as Usual Section
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 4.w),
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: theme.colorScheme.outline.withValues(alpha: 0.2),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: theme.colorScheme.shadow.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 64,
                              color: AppTheme.getSuccessColor(theme.brightness == Brightness.light),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              'Business as Usual',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: AppTheme.getSuccessColor(theme.brightness == Brightness.light),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Your account is secure and ready for authentication requests.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 3.h),
                            Container(
                              padding: EdgeInsets.all(4.w),
                              decoration: BoxDecoration(
                                color: AppTheme.getSuccessColor(theme.brightness == Brightness.light).withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTheme.getSuccessColor(theme.brightness == Brightness.light).withValues(alpha: 0.2),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.security_rounded,
                                    color: AppTheme.getSuccessColor(theme.brightness == Brightness.light),
                                    size: 24,
                                  ),
                                  SizedBox(width: 3.w),
                                  Expanded(
                                    child: Text(
                                      'Ready to authenticate requests from your connected services.',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: AppTheme.getSuccessColor(theme.brightness == Brightness.light),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20.h), // Space for floating button
                    ],
                  ),
                ),
              ),

              // History Tab
              SingleChildScrollView(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                child: Column(
                  children: [
                    SizedBox(height: 2.h),
                    
                    // History Header
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Authentication History',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 3.w,
                              vertical: 1.h,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Secure & Private',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 3.h),
                    
                    // History Content
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 4.w),
                      padding: EdgeInsets.all(6.w),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.colorScheme.outline.withValues(alpha: 0.2),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: 64,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            'No History Available',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Authentication history is not stored for your privacy and security. This ensures that your authentication patterns cannot be tracked or compromised.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 3.h),
                          Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: theme.colorScheme.primary.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.security_rounded,
                                  color: theme.colorScheme.primary,
                                  size: 24,
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child: Text(
                                    'All authentication requests are processed securely without storing personal data.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Settings Tab
              SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: 4.w,
                  right: 4.w,
                  top: 4.w,
                  bottom: MediaQuery.of(context).padding.bottom + 56 + 4.w, // Account for bottom nav bar
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 2.h),
                    Text(
                      'Quick Settings',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: CustomIconWidget(
                              iconName: 'account_circle',
                              color: theme.colorScheme.primary,
                              size: 24,
                            ),
                            title: const Text('Account Settings'),
                            subtitle:
                                const Text('Manage your profile and security'),
                            trailing: CustomIconWidget(
                              iconName: 'chevron_right',
                              color: theme.colorScheme.onSurfaceVariant,
                              size: 24,
                            ),
                            onTap: () {
                              Navigator.pushNamed(context, '/account-settings');
                            },
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: CustomIconWidget(
                              iconName: 'notifications',
                              color: theme.colorScheme.primary,
                              size: 24,
                            ),
                            title: const Text('Notification Settings'),
                            subtitle:
                                const Text('Configure push notifications'),
                            trailing: Switch(
                              value: true,
                              onChanged: (value) {
                                // Handle notification toggle
                              },
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: CustomIconWidget(
                              iconName: 'fingerprint',
                              color: theme.colorScheme.primary,
                              size: 24,
                            ),
                            title: const Text('Biometric Authentication'),
                            subtitle:
                                const Text('Use fingerprint or face unlock'),
                            trailing: Switch(
                              value: true,
                              onChanged: (value) {
                                // Handle biometric toggle
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      'Security',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: CustomIconWidget(
                              iconName: 'lock',
                              color: theme.colorScheme.error,
                              size: 24,
                            ),
                            title: const Text('Emergency Lock'),
                            subtitle:
                                const Text('Immediately lock your account'),
                            trailing: CustomIconWidget(
                              iconName: 'chevron_right',
                              color: theme.colorScheme.onSurfaceVariant,
                              size: 24,
                            ),
                            onTap: _handleEmergencyLock,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: CustomIconWidget(
                              iconName: 'visibility',
                              color: theme.colorScheme.primary,
                              size: 24,
                            ),
                            title: const Text('Show Emergency Lock Icon'),
                            subtitle: const Text('Display floating emergency lock button on dashboard'),
                            trailing: Switch(
                              value: _showEmergencyLockIcon,
                              onChanged: _toggleEmergencyLockIcon,
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: CustomIconWidget(
                              iconName: 'help',
                              color: theme.colorScheme.primary,
                              size: 24,
                            ),
                            title: const Text('Help & Support'),
                            subtitle: const Text('Get help with your account'),
                            trailing: CustomIconWidget(
                              iconName: 'chevron_right',
                              color: theme.colorScheme.onSurfaceVariant,
                              size: 24,
                            ),
                            onTap: () {
                              // Navigate to help
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Emergency Lock Button (only on Dashboard tab and when enabled)
          if (_currentTabIndex == 0 && _showEmergencyLockIcon)
            EmergencyLockButtonWidget(
              onPressed: _handleEmergencyLock,
            ),

          // Loading Overlay
          if (_isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.3),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
        ),
      ),
    );
  }
}
