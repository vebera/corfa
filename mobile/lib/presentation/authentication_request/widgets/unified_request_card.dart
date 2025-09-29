import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class UnifiedRequestCard extends StatelessWidget {
  final Map<String, dynamic> requestData;

  const UnifiedRequestCard({
    super.key,
    required this.requestData,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: 90.w,
      margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // App icon and name
          _buildAppHeader(context),
          
          SizedBox(height: 2.h),
          
          // Risk level badge
          _buildRiskBadge(context),
          
          SizedBox(height: 2.h),
          
          // Compact details
          _buildCompactDetails(context),
        ],
      ),
    );
  }

  Widget _buildAppHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        _buildServiceLogo(context),
        SizedBox(width: 3.w),
        Expanded(
          child: Text(
            requestData['serviceName'] as String? ?? 'Corporate Portal',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildServiceLogo(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 12.w,
      height: 12.w,
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Center(
        child: CustomIconWidget(
          iconName: 'apps',
          color: colorScheme.onSurfaceVariant,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildRiskBadge(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final riskLevel = requestData['riskLevel'] as String? ?? 'low';

    Color indicatorColor;
    String riskText;

    switch (riskLevel.toLowerCase()) {
      case 'high':
        indicatorColor = colorScheme.error;
        riskText = 'High Risk';
        break;
      case 'medium':
        indicatorColor = AppTheme.getWarningColor(theme.brightness == Brightness.light);
        riskText = 'Medium Risk';
        break;
      default:
        indicatorColor = AppTheme.getSuccessColor(theme.brightness == Brightness.light);
        riskText = 'Low Risk';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: indicatorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: indicatorColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        riskText,
        style: theme.textTheme.bodySmall?.copyWith(
          color: indicatorColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildCompactDetails(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final timestamp = requestData['timestamp'] as DateTime? ?? DateTime.now();

    final timeString =
        '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    final dateString = '${timestamp.day.toString().padLeft(2, '0')}/${timestamp.month.toString().padLeft(2, '0')}/${timestamp.year}';

    return Column(
      children: [
        // Timestamp
        _buildCompactRow(
          context,
          'access_time',
          '$timeString on $dateString',
          colorScheme.primary,
        ),
        
        SizedBox(height: 1.5.h),
        
        // Location
        _buildCompactRow(
          context,
          'location_on',
          requestData['location'] as String? ?? 'San Francisco, CA, USA',
          colorScheme.secondary,
        ),
        
        SizedBox(height: 1.5.h),
        
        // Device and IP in one row
        Row(
          children: [
            Expanded(
              child: _buildCompactRow(
                context,
                'devices',
                requestData['device'] as String? ?? 'Chrome on Windows 11',
                colorScheme.tertiary,
              ),
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: _buildCompactRow(
                context,
                'public',
                requestData['ipAddress'] as String? ?? '192.168.1.100',
                colorScheme.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCompactRow(
    BuildContext context,
    String iconName,
    String value,
    Color iconColor,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        CustomIconWidget(
          iconName: iconName,
          color: iconColor,
          size: 16,
        ),
        SizedBox(width: 2.w),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildSecuritySection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          // Security header
          Row(
            children: [
              CustomIconWidget(
                iconName: 'security',
                color: colorScheme.primary,
                size: 22,
              ),
              SizedBox(width: 2.w),
              Text(
                'Security Details',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 3.h),
          
          // Security details grid
          _buildSecurityGrid(context),
        ],
      ),
    );
  }

  Widget _buildSecurityGrid(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        _buildDetailRow(
          context,
          'IP Address',
          requestData['ipAddress'] as String? ?? '192.168.1.100',
          'location_on',
          colorScheme.primary,
        ),
        SizedBox(height: 2.5.h),
        _buildDetailRow(
          context,
          'Location',
          requestData['location'] as String? ?? 'San Francisco, CA, USA',
          'public',
          colorScheme.secondary,
        ),
        SizedBox(height: 2.5.h),
        _buildDetailRow(
          context,
          'Device',
          requestData['device'] as String? ?? 'Chrome on Windows 11',
          'devices',
          colorScheme.tertiary,
        ),
        SizedBox(height: 2.5.h),
        _buildDetailRow(
          context,
          'Service',
          requestData['service'] as String? ?? 'Corporate Portal',
          'business',
          colorScheme.primary,
        ),
      ],
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value,
    String iconName,
    Color iconColor,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomIconWidget(
              iconName: iconName,
              color: iconColor,
              size: 18,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
