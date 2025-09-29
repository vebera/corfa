import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FooterSectionWidget extends StatelessWidget {
  final VoidCallback onSignOut;

  const FooterSectionWidget({
    super.key,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Sign Out Button
        Container(
          width: double.infinity,
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: ElevatedButton.icon(
            onPressed: () => _showSignOutDialog(context),
            icon: CustomIconWidget(
              iconName: 'logout',
              color: Colors.white,
              size: 20,
            ),
            label: const Text('Sign Out'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 2.5.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(3.w),
              ),
            ),
          ),
        ),

        // Version and Legal Information
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(4.w),
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(3.w),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.shadow.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildInfoItem(
                context,
                icon: 'info',
                title: 'Version',
                subtitle: 'CorFA v0.1.0',
                onTap: () => _showVersionDialog(context),
              ),
              _buildDivider(context),
              _buildInfoItem(
                context,
                icon: 'privacy_tip',
                title: 'Privacy Policy',
                subtitle: 'How we protect your data',
                onTap: () => _showPrivacyDialog(context),
              ),
              _buildDivider(context),
              _buildInfoItem(
                context,
                icon: 'gavel',
                title: 'Terms of Service',
                subtitle: 'Usage terms and conditions',
                onTap: () => _showTermsDialog(context),
              ),
              _buildDivider(context),
              _buildInfoItem(
                context,
                icon: 'security',
                title: 'Security Certifications',
                subtitle: 'SOC 2, ISO 27001 compliant',
                onTap: () => _showCertificationsDialog(context),
              ),
            ],
          ),
        ),

        // Copyright
        Padding(
          padding: EdgeInsets.all(4.w),
          child: Text(
            '© 2025 CorFA. All rights reserved.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ),

        SizedBox(height: 2.h),
      ],
    );
  }

  Widget _buildInfoItem(
    BuildContext context, {
    required String icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(2.w),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 1.h),
        child: Row(
          children: [
            Container(
              width: 10.w,
              height: 10.w,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(2.w),
              ),
              child: CustomIconWidget(
                iconName: icon,
                color: theme.colorScheme.primary,
                size: 24,
              ),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            CustomIconWidget(
              iconName: 'chevron_right',
              color: theme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 2.h),
      height: 1,
      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'logout',
              color: Theme.of(context).colorScheme.error,
              size: 24,
            ),
            SizedBox(width: 2.w),
            const Text('Sign Out'),
          ],
        ),
        content: const Text(
          'Are you sure you want to sign out? You will need to sign in again to receive authentication requests.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onSignOut();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showVersionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Version Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildVersionItem('App Version', 'v2.1.0'),
            _buildVersionItem('Build Number', '2024.08.27.001'),
            _buildVersionItem('Flutter Version', '3.16.0'),
            _buildVersionItem('Platform', 'Android/iOS'),
            SizedBox(height: 2.h),
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(2.w),
              ),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'check_circle',
                    color: AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light),
                    size: 20,
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Text(
                      'Your app is up to date',
                      style: TextStyle(
                        color: AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildVersionItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'monospace',
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'CorFA is committed to protecting your privacy and security. '
            'We collect only the minimum data necessary to provide authentication services.\n\n'
            'Data We Collect:\n'
            '• Authentication requests and responses\n'
            '• Device information for security purposes\n'
            '• Usage analytics to improve our service\n\n'
            'Data Protection:\n'
            '• All data is encrypted in transit and at rest\n'
            '• We never share personal data with third parties\n'
            '• You can request data deletion at any time\n\n'
            'For complete privacy policy, visit our website.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Opening full privacy policy...')),
              );
            },
            child: const Text('Read Full Policy'),
          ),
        ],
      ),
    );
  }

  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Text(
            'By using CorFA, you agree to the following terms:\n\n'
            'Service Usage:\n'
            '• Use the service only for legitimate authentication purposes\n'
            '• Do not attempt to circumvent security measures\n'
            '• Report security vulnerabilities responsibly\n\n'
            'Account Responsibilities:\n'
            '• Keep your credentials secure\n'
            '• Use strong passwords and enable biometric authentication\n'
            '• Notify us immediately of any unauthorized access\n\n'
            'Service Availability:\n'
            '• We strive for 99.9% uptime but cannot guarantee uninterrupted service\n'
            '• Maintenance windows will be announced in advance\n\n'
            'For complete terms, visit our website.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Opening full terms of service...')),
              );
            },
            child: const Text('Read Full Terms'),
          ),
        ],
      ),
    );
  }

  void _showCertificationsDialog(BuildContext context) {
    final certifications = [
      {
        'name': 'SOC 2 Type II',
        'description': 'Security, availability, and confidentiality controls',
        'status': 'Certified',
        'icon': 'verified',
      },
      {
        'name': 'ISO 27001',
        'description': 'Information security management systems',
        'status': 'Certified',
        'icon': 'security',
      },
      {
        'name': 'GDPR Compliant',
        'description': 'European data protection regulation',
        'status': 'Compliant',
        'icon': 'privacy_tip',
      },
      {
        'name': 'FIDO Alliance',
        'description': 'Authentication standards certification',
        'status': 'Member',
        'icon': 'badge',
      },
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Security Certifications'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: certifications.length,
            itemBuilder: (context, index) {
              final cert = certifications[index];
              return ListTile(
                leading: CustomIconWidget(
                  iconName: cert['icon'] as String,
                  color: AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light),
                  size: 24,
                ),
                title: Text(cert['name'] as String),
                subtitle: Text(cert['description'] as String),
                trailing: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color: AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(1.w),
                  ),
                  child: Text(
                    cert['status'] as String,
                    style: TextStyle(
                      color: AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
