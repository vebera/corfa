import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Security logo widget for the login screen
/// Displays the CorFA brand logo with security-focused design
class SecurityLogoWidget extends StatelessWidget {
  const SecurityLogoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80.w,
      height: 25.h,
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Main logo container with security shield design
          Container(
            width: 20.w,
            height: 12.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.lightTheme.colorScheme.primary,
                  AppTheme.lightTheme.colorScheme.primaryContainer,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.lightTheme.colorScheme.shadow
                      .withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: 'security',
                color: Colors.white,
                size: 8.w,
              ),
            ),
          ),

          SizedBox(height: 2.h),

          // App name with security emphasis
          Text(
            'CorFA',
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppTheme.lightTheme.colorScheme.primary,
              letterSpacing: 0.5,
            ),
          ),

          SizedBox(height: 0.5.h),

          // MFA subtitle
          Text(
            'Multi-Factor Authentication',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),

          SizedBox(height: 1.h),

          // Security indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSecurityBadge('SSL'),
              SizedBox(width: 2.w),
              _buildSecurityBadge('256-bit'),
              SizedBox(width: 2.w),
              _buildSecurityBadge('Enterprise'),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds a small security badge indicator
  Widget _buildSecurityBadge(String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primaryContainer
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 8.sp,
          fontWeight: FontWeight.w600,
          color: AppTheme.lightTheme.colorScheme.primary,
        ),
      ),
    );
  }
}
