import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import './widgets/onboarding_navigation_widget.dart';
import './widgets/onboarding_page_widget.dart';
import './widgets/page_indicator_widget.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  int _currentPage = 0;
  static const int _totalPages = 3;

  // Mock data for onboarding pages
  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "Enhanced Security",
      "description":
          "Multi-factor authentication adds an extra layer of protection to your accounts, keeping your data safe from unauthorized access.",
      "bulletPoints": [
        "Protect against password breaches",
        "Secure your sensitive information",
        "Peace of mind with every login",
        "Industry-standard security protocols"
      ],
      "iconName": "security",
      "iconColor": AppTheme.lightTheme.colorScheme.primary,
      "imagePath":
          "https://images.unsplash.com/photo-1563013544-824ae1b704d3?fm=jpg&q=60&w=800&ixlib=rb-4.0.3"
    },
    {
      "title": "Instant Push Notifications",
      "description":
          "Receive real-time authentication requests directly on your device. Approve or deny access with a simple tap.",
      "bulletPoints": [
        "Real-time authentication alerts",
        "One-tap approval process",
        "Detailed request information",
        "Works even when app is closed"
      ],
      "iconName": "notifications_active",
      "iconColor": AppTheme.lightTheme.colorScheme.tertiary,
      "imagePath":
          "https://images.unsplash.com/photo-1512941937669-90a1b58e7e9c?fm=jpg&q=60&w=800&ixlib=rb-4.0.3"
    },
    {
      "title": "Biometric Integration",
      "description":
          "Use your fingerprint, face recognition, or device PIN to add an extra security layer before approving authentication requests.",
      "bulletPoints": [
        "TouchID and FaceID support",
        "Fingerprint authentication",
        "Device PIN verification",
        "Secure biometric storage"
      ],
      "iconName": "fingerprint",
      "iconColor": AppTheme.getSuccessColor(true),
      "imagePath":
          "https://images.unsplash.com/photo-1558618666-fcd25c85cd64?fm=jpg&q=60&w=800&ixlib=rb-4.0.3"
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              itemCount: _totalPages,
              itemBuilder: (context, index) => OnboardingPageWidget(
                title: (_onboardingData[index]["title"] as String),
                description: (_onboardingData[index]["description"] as String),
                bulletPoints: (_onboardingData[index]["bulletPoints"] as List)
                    .cast<String>(),
                iconName: (_onboardingData[index]["iconName"] as String),
                iconColor: (_onboardingData[index]["iconColor"] as Color),
                imagePath: (_onboardingData[index]["imagePath"] as String?),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(vertical: 2.h),
            child: PageIndicatorWidget(
              currentPage: _currentPage,
              totalPages: _totalPages,
              activeColor: AppTheme.lightTheme.colorScheme.primary,
              inactiveColor: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
            ),
          ),
          OnboardingNavigationWidget(
            currentPage: _currentPage,
            totalPages: _totalPages,
            onNext: _nextPage,
            onSkip: _skipOnboarding,
            onGetStarted: _getStarted,
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
    HapticFeedback.selectionClick();
    _animationController.forward().then((_) {
      _animationController.reset();
    });
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skipOnboarding() {
    _navigateToLogin();
  }

  void _getStarted() {
    _navigateToLogin();
  }

  void _navigateToLogin() {
    Navigator.pushReplacementNamed(context, '/login-screen');
  }
}
