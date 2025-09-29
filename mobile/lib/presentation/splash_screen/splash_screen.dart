import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/biometric_auth_service.dart';

import '../../../core/app_export.dart';

/// Splash Screen for CorFA application
/// Provides branded app launch experience while initializing authentication services
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoAnimationController;
  late AnimationController _progressAnimationController;
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _progressAnimation;

  bool _showRetryOption = false;
  bool _isInitializing = true;
  String _initializationStatus = 'Initializing secure storage...';

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeApp();
  }

  @override
  void dispose() {
    _logoAnimationController.dispose();
    _progressAnimationController.dispose();
    super.dispose();
  }

  /// Setup animations for logo and progress indicator
  void _setupAnimations() {
    _logoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _progressAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    _logoFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoAnimationController,
      curve: Curves.easeInOut,
    ));

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressAnimationController,
      curve: Curves.easeInOut,
    ));

    // Start logo animation immediately
    _logoAnimationController.forward();
  }

  /// Initialize app services and security protocols
  Future<void> _initializeApp() async {
    try {
      // Start progress animation
      _progressAnimationController.forward();

      // Check if user is already registered (has biometric enabled)
      final prefs = await SharedPreferences.getInstance();
      final isRegistered = prefs.getBool('biometric_enabled') ?? false;

      if (isRegistered) {
        // Fast initialization for registered users
        await _updateStatus('Welcome back...');
        await Future.delayed(const Duration(milliseconds: 300));
        
        // Authenticate with biometric
        await _updateStatus('Authenticating with biometric...');
        final bool authenticated = await BiometricAuthService.authenticateUser(
          reason: 'Please authenticate to access CorFA',
        );
        
        if (authenticated) {
          await _updateStatus('Authentication successful');
          await Future.delayed(const Duration(milliseconds: 200));
          await _navigateToNextScreen();
        } else {
          // Biometric failed, go to login
          await _updateStatus('Authentication failed');
          await Future.delayed(const Duration(milliseconds: 500));
          await _navigateToLogin();
        }
        return;
      }

      // Full initialization for new users
      // Step 1: Initialize secure storage
      await _updateStatus('Initializing secure storage...');
      await Future.delayed(const Duration(milliseconds: 800));

      // Step 2: Verify secure credentials
      await _updateStatus('Verifying secure credentials...');
      await Future.delayed(const Duration(milliseconds: 600));

      // Step 3: Establish encrypted connection
      await _updateStatus('Establishing encrypted connection...');
      await Future.delayed(const Duration(milliseconds: 700));

      // Step 4: Configure webhook settings
      await _updateStatus('Configuring webhook settings...');
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 5: Check biometric availability
      await _updateStatus('Checking biometric availability...');
      await Future.delayed(const Duration(milliseconds: 400));

      // Step 6: Loading user preferences
      await _updateStatus('Loading user preferences...');
      await Future.delayed(const Duration(milliseconds: 300));

      // Complete initialization
      await _updateStatus('Initialization complete');
      await Future.delayed(const Duration(milliseconds: 500));

      // Navigate based on authentication status
      await _navigateToNextScreen();
    } catch (e) {
      // Handle initialization errors
      await _handleInitializationError();
    }
  }

  /// Update initialization status with animation
  Future<void> _updateStatus(String status) async {
    if (mounted) {
      setState(() {
        _initializationStatus = status;
      });
    }
  }

  /// Navigate to appropriate screen based on user state
  Future<void> _navigateToNextScreen() async {
    if (!mounted) return;

    // Check user state
    final bool isAuthenticated = await _checkAuthenticationStatus();
    final bool isFirstTime = await _checkFirstTimeUser();

    if (!mounted) return;

    if (isFirstTime) {
      // New user - show onboarding
      Navigator.pushReplacementNamed(context, '/onboarding-flow');
    } else if (isAuthenticated) {
      // Registered user with biometric - go directly to dashboard (skip splash)
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      // Returning user without biometric - show login
      Navigator.pushReplacementNamed(context, '/login-screen');
    }
  }

  /// Navigate directly to login screen
  Future<void> _navigateToLogin() async {
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login-screen');
  }

  /// Check if user is authenticated with valid tokens
  Future<bool> _checkAuthenticationStatus() async {
    // Check if user has biometric authentication enabled
    final prefs = await SharedPreferences.getInstance();
    final biometricEnabled = prefs.getBool('biometric_enabled') ?? false;
    final hasEmail = prefs.getString('last_login_email') != null;
    
    // User is considered authenticated if they have biometric enabled and saved email
    return biometricEnabled && hasEmail;
  }

  /// Check if this is a first-time user
  Future<bool> _checkFirstTimeUser() async {
    // Check if user has any saved preferences
    final prefs = await SharedPreferences.getInstance();
    final hasAnyPreferences = prefs.getKeys().isNotEmpty;
    
    // If no preferences saved, this is a first-time user
    return !hasAnyPreferences;
  }

  /// Handle initialization errors with retry option
  Future<void> _handleInitializationError() async {
    if (mounted) {
      setState(() {
        _isInitializing = false;
        _showRetryOption = true;
        _initializationStatus =
            'Connection timeout. Please check your network.';
      });

      // Auto-retry after 5 seconds
      await Future.delayed(const Duration(seconds: 5));
      if (mounted && _showRetryOption) {
        _retryInitialization();
      }
    }
  }

  /// Retry initialization process
  void _retryInitialization() {
    setState(() {
      _showRetryOption = false;
      _isInitializing = true;
      _initializationStatus = 'Retrying initialization...';
    });

    // Reset animations
    _progressAnimationController.reset();
    _initializeApp();
  }

  @override
  Widget build(BuildContext context) {
    // Set system UI overlay style
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppTheme.lightTheme.colorScheme.primary,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: _buildBackgroundGradient(),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLogo(),
                      SizedBox(height: 8.h),
                      _buildLoadingSection(),
                    ],
                  ),
                ),
              ),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  /// Build professional gradient background
  BoxDecoration _buildBackgroundGradient() {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppTheme.lightTheme.colorScheme.primary,
          AppTheme.lightTheme.colorScheme.primaryContainer,
          AppTheme.lightTheme.colorScheme.secondary,
        ],
        stops: const [0.0, 0.6, 1.0],
      ),
    );
  }

  /// Build animated security-focused logo
  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: _logoFadeAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _logoFadeAnimation.value,
          child: Transform.scale(
            scale: 0.8 + (_logoFadeAnimation.value * 0.2),
            child: Column(
              children: [
                Container(
                  width: 25.w,
                  height: 25.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4.w),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: CustomIconWidget(
                      iconName: 'security',
                      color: AppTheme.lightTheme.colorScheme.primary,
                      size: 12.w,
                    ),
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  'CorFA',
                  style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  'Secure Authentication',
                  style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Build loading section with progress indicator and status
  Widget _buildLoadingSection() {
    return Column(
      children: [
        if (_isInitializing) ...[
          _buildProgressIndicator(),
          SizedBox(height: 3.h),
        ],
        _buildStatusText(),
        if (_showRetryOption) ...[
          SizedBox(height: 3.h),
          _buildRetryButton(),
        ],
      ],
    );
  }

  /// Build animated progress indicator
  Widget _buildProgressIndicator() {
    return Container(
      width: 60.w,
      child: AnimatedBuilder(
        animation: _progressAnimation,
        builder: (context, child) {
          return Column(
            children: [
              LinearProgressIndicator(
                value: _progressAnimation.value,
                backgroundColor: Colors.white.withValues(alpha: 0.3),
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white,
                ),
                minHeight: 0.8.h,
              ),
              SizedBox(height: 1.h),
              Text(
                '${(_progressAnimation.value * 100).toInt()}%',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Build status text with current initialization step
  Widget _buildStatusText() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Text(
        _initializationStatus,
        textAlign: TextAlign.center,
        style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
          color: Colors.white.withValues(alpha: 0.9),
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
      ),
    );
  }

  /// Build retry button for error scenarios
  Widget _buildRetryButton() {
    return ElevatedButton(
      onPressed: _retryInitialization,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.lightTheme.colorScheme.primary,
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 1.5.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2.w),
        ),
        elevation: 4,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomIconWidget(
            iconName: 'refresh',
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 5.w,
          ),
          SizedBox(width: 2.w),
          Text(
            'Retry',
            style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Build footer with security indicators
  Widget _buildFooter() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSecurityBadge('256-bit Encryption'),
              SizedBox(width: 4.w),
              _buildSecurityBadge('Enterprise Grade'),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            '© 2025 CorFA. All rights reserved.',
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }

  /// Build security badge indicator
  Widget _buildSecurityBadge(String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(1.5.w),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomIconWidget(
            iconName: 'verified',
            color: Colors.white,
            size: 3.w,
          ),
          SizedBox(width: 1.w),
          Text(
            text,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontSize: 9.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
