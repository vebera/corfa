import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ActionButtonsWidget extends StatefulWidget {
  final VoidCallback? onApprove;
  final VoidCallback? onDeny;
  final bool isLoading;

  const ActionButtonsWidget({
    super.key,
    this.onApprove,
    this.onDeny,
    this.isLoading = false,
  });

  @override
  State<ActionButtonsWidget> createState() => _ActionButtonsWidgetState();
}

class _ActionButtonsWidgetState extends State<ActionButtonsWidget> {
  bool _isApproving = false;
  bool _isDenying = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
      child: Column(
        children: [
          // Approve Button
          SizedBox(
            width: double.infinity,
            height: 6.h,
            child: ElevatedButton(
              onPressed: widget.isLoading || _isApproving || _isDenying
                  ? null
                  : () => _handleApprove(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successLight,
                foregroundColor: Colors.white,
                elevation: 4,
                shadowColor: AppTheme.successLight.withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isApproving
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          'Verifying...',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'check_circle',
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Approve Request',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          SizedBox(height: 2.h),
          // Deny Button
          SizedBox(
            width: double.infinity,
            height: 6.h,
            child: OutlinedButton(
              onPressed: widget.isLoading || _isApproving || _isDenying
                  ? null
                  : () => _handleDeny(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.error,
                side: BorderSide(
                  color: colorScheme.error,
                  width: 2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isDenying
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                colorScheme.error),
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          'Denying...',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'cancel',
                          color: colorScheme.error,
                          size: 20,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Deny Request',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          SizedBox(height: 2.h),
          // Additional Security Options
          _buildSecurityOptions(context),
        ],
      ),
    );
  }

  Widget _buildSecurityOptions(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Divider(
          color: colorScheme.outline.withValues(alpha: 0.3),
          thickness: 1,
        ),
        SizedBox(height: 1.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: () => _showWasThisYouDialog(context),
              icon: CustomIconWidget(
                iconName: 'help_outline',
                color: colorScheme.primary,
                size: 16,
              ),
              label: Text(
                'Was this you?',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ),
            Container(
              width: 1,
              height: 20,
              color: colorScheme.outline.withValues(alpha: 0.3),
            ),
            TextButton.icon(
              onPressed: () => _showReportSuspiciousDialog(context),
              icon: CustomIconWidget(
                iconName: 'report',
                color: colorScheme.error,
                size: 16,
              ),
              label: Text(
                'Report Suspicious',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.error,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _handleApprove(BuildContext context) async {
    HapticFeedback.mediumImpact();

    setState(() {
      _isApproving = true;
    });

    // Simulate biometric verification
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isApproving = false;
    });

    widget.onApprove?.call();
  }

  void _handleDeny(BuildContext context) async {
    HapticFeedback.lightImpact();

    setState(() {
      _isDenying = true;
    });

    // Simulate processing
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isDenying = false;
    });

    widget.onDeny?.call();
  }

  void _showWasThisYouDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Authentication Confirmation'),
        content: const Text(
          'If this authentication request was initiated by you, please approve it. '
          'If you did not initiate this request, please deny it and consider '
          'changing your password.',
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

  void _showReportSuspiciousDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Suspicious Activity'),
        content: const Text(
          'If you believe this authentication request is suspicious or '
          'unauthorized, we recommend denying the request and contacting '
          'your system administrator immediately.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Handle reporting logic here
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Suspicious activity reported'),
                ),
              );
            },
            child: const Text('Report'),
          ),
        ],
      ),
    );
  }
}
