import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/countdown_timer_widget.dart';
import './widgets/request_queue_widget.dart';
import './widgets/slide_to_approve_widget.dart';
import './widgets/unified_request_card.dart';

class AuthenticationRequest extends StatefulWidget {
  const AuthenticationRequest({super.key});

  @override
  State<AuthenticationRequest> createState() => _AuthenticationRequestState();
}

class _AuthenticationRequestState extends State<AuthenticationRequest>
    with TickerProviderStateMixin {
  late PageController _pageController;
  int _currentRequestIndex = 0;
  bool _isProcessing = false;
  bool _showSuccessScreen = false;
  bool _showFailureScreen = false;
  String _resultMessage = '';

  // Mock authentication requests data
  final List<Map<String, dynamic>> _authRequests = [
    {
      "id": "req_001",
      "serviceName": "Corporate Portal",
      "serviceLogo":
          "https://images.unsplash.com/photo-1560472354-b33ff0c44a43?w=100&h=100&fit=crop&crop=center",
      "timestamp": DateTime.now().subtract(const Duration(minutes: 2)),
      "ipAddress": "192.168.1.100",
      "location": "Zurich, Switzerland",
      "device": "Chrome on Windows 11",
      "service": "Corporate Portal",
      "riskLevel": "low",
      "expiresIn": 300,
    },
    {
      "id": "req_002",
      "serviceName": "Email Server",
      "serviceLogo":
          "https://images.unsplash.com/photo-1596526131083-e8c633c948d2?w=100&h=100&fit=crop&crop=center",
      "timestamp": DateTime.now().subtract(const Duration(minutes: 5)),
      "ipAddress": "203.0.113.45",
      "location": "Berlin, Germany",
      "device": "Safari on iPhone 15",
      "service": "Exchange Email",
      "riskLevel": "medium",
      "expiresIn": 240,
    },
    {
      "id": "req_003",
      "serviceName": "VPN Gateway",
      "serviceLogo":
          "https://images.unsplash.com/photo-1563206767-5b18f218e8de?w=100&h=100&fit=crop&crop=center",
      "timestamp": DateTime.now().subtract(const Duration(minutes: 1)),
      "ipAddress": "198.51.100.22",
      "location": "Unknown Location",
      "device": "Firefox on Ubuntu Linux",
      "service": "VPN Access",
      "riskLevel": "high",
      "expiresIn": 180,
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    // Simulate receiving push notification data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showModalPresentation();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showModalPresentation() {
    HapticFeedback.mediumImpact();
    // Modal presentation is simulated by the full-screen design
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_showSuccessScreen) {
      return _buildResultScreen(
        context,
        isSuccess: true,
        message: _resultMessage,
      );
    }

    if (_showFailureScreen) {
      return _buildResultScreen(
        context,
        isSuccess: false,
        message: _resultMessage,
      );
    }

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Modal header with dismiss option
            _buildModalHeader(context),

            // Main content area
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _authRequests.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentRequestIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final requestData = _authRequests[index];
                  return _buildRequestContent(context, requestData);
                },
              ),
            ),

            // Queue navigation (if multiple requests)
            if (_authRequests.length > 1)
              RequestQueueWidget(
                requests: _authRequests,
                currentIndex: _currentRequestIndex,
                onRequestChanged: (index) {
                  _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              ),

            // Slide to approve widget
            SlideToApproveWidget(
              onApprove: () => _handleApprove(context),
              onDeny: () => _handleDeny(context),
              isLoading: _isProcessing,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModalHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _dismissModal(context),
            child: Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outline.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const Spacer(),
          Text(
            'Authentication Request',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => _dismissModal(context),
            icon: CustomIconWidget(
              iconName: 'close',
              color: colorScheme.onSurfaceVariant,
              size: 20,
            ),
            tooltip: 'Close',
          ),
        ],
      ),
    );
  }

  Widget _buildRequestContent(
      BuildContext context, Map<String, dynamic> requestData) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Column(
        children: [
          // Unified request card with service info and security details
          UnifiedRequestCard(requestData: requestData),

          SizedBox(height: 2.h),

          // Countdown timer
          CountdownTimerWidget(
            initialSeconds: requestData['expiresIn'] as int? ?? 300,
            onExpired: () => _handleExpiration(context),
          ),

          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildResultScreen(BuildContext context,
      {required bool isSuccess, required String message}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: isSuccess
          ? AppTheme.successLight.withValues(alpha: 0.1)
          : colorScheme.error.withValues(alpha: 0.1),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(8.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Result icon
                Container(
                  width: 25.w,
                  height: 25.w,
                  decoration: BoxDecoration(
                    color:
                        isSuccess ? AppTheme.successLight : colorScheme.error,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: CustomIconWidget(
                      iconName: isSuccess ? 'check' : 'close',
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),

                SizedBox(height: 4.h),

                // Result title
                Text(
                  isSuccess ? 'Request Approved' : 'Request Denied',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color:
                        isSuccess ? AppTheme.successLight : colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 2.h),

                // Result message
                Text(
                  message,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 6.h),

                // Auto-dismiss indicator
                Column(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colorScheme.primary,
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Returning to dashboard...',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleApprove(BuildContext context) async {
    setState(() {
      _isProcessing = true;
    });

    HapticFeedback.heavyImpact();

    // Show success immediately
    setState(() {
      _isProcessing = false;
      _showSuccessScreen = true;
      _resultMessage =
          'Request approved successfully. The requesting service has been notified.';
    });

    // Auto-dismiss after showing success
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/dashboard',
        (route) => false,
      );
    });
  }

  void _handleDeny(BuildContext context) async {
    setState(() {
      _isProcessing = true;
    });

    HapticFeedback.mediumImpact();

    // Show failure immediately
    setState(() {
      _isProcessing = false;
      _showFailureScreen = true;
      _resultMessage =
          'Request denied. The requesting service has been notified.';

    });

    // Auto-dismiss after showing result
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/dashboard',
        (route) => false,
      );
    });
  }

  void _handleExpiration(BuildContext context) {
    HapticFeedback.lightImpact();

    setState(() {
      _showFailureScreen = true;
      _resultMessage =
          'Authentication request expired. Please try again if you need access.';
    });

    // Auto-dismiss after showing expiration
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/dashboard',
        (route) => false,
      );
    });
  }

  void _dismissModal(BuildContext context) {
    HapticFeedback.lightImpact();
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/dashboard',
      (route) => false,
    );
  }
}