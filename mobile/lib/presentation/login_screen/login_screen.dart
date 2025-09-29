import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/biometric_auth_service.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/biometric_prompt_widget.dart';
import './widgets/email_input_widget.dart';
import './widgets/password_input_widget.dart';
import './widgets/security_logo_widget.dart';
import 'widgets/biometric_prompt_widget.dart';
import 'widgets/email_input_widget.dart';
import 'widgets/password_input_widget.dart';
import 'widgets/security_logo_widget.dart';

/// Login Screen for CorFA application
/// Provides secure user authentication with enterprise-grade validation
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  // State variables
  bool _isLoading = false;
  bool _isFormValid = false;
  bool _showBiometricPrompt = false;
  bool _isReturningUser = false;
  String? _emailError;
  String? _passwordError;
  bool _rememberMe = false;

  // Mock credentials for demonstration
  final Map<String, String> _mockCredentials = {
    'admin@corfa.app': 'SecurePass123!',
    'user@corfa.app': 'Enterprise456@',
    'demo@corfa.app': 'Demo789#Auth',
  };

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateForm);
    _passwordController.addListener(_validateForm);
    _loadSavedCredentials();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  /// Load saved email from secure storage
  void _loadSavedCredentials() async {
    // Load saved credentials and biometric preference
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('last_login_email') ?? 'admin@corfa.app';
    final biometricEnabled = prefs.getBool('biometric_enabled') ?? false;
    
    if (mounted) {
      setState(() {
        _emailController.text = savedEmail;
        _validateForm();
        
        // If biometric is enabled, authenticate immediately
        if (biometricEnabled) {
          _isReturningUser = true;
          _showBiometricPrompt = true;
          _authenticateWithBiometric();
        }
      });
    }
  }

  /// Validate form inputs
  void _validateForm() {
    final email = _emailController.text;
    final password = _passwordController.text;

    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    final isEmailValid = emailRegex.hasMatch(email);
    final isPasswordValid = password.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password) &&
        RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);

    setState(() {
      _isFormValid = isEmailValid && isPasswordValid;
    });
  }

  /// Handle sign in process
  Future<void> _handleSignIn() async {
    if (!_isFormValid || _isLoading) return;

    // Clear previous errors
    setState(() {
      _emailError = null;
      _passwordError = null;
      _isLoading = true;
    });

    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    try {
      // Simulate authentication delay
      await Future.delayed(const Duration(seconds: 2));

      final email = _emailController.text.trim();
      final password = _passwordController.text;

      // Check mock credentials
      if (_mockCredentials.containsKey(email) &&
          _mockCredentials[email] == password) {
        // Success - provide haptic feedback
        HapticFeedback.selectionClick();

        // Show success toast
        Fluttertoast.showToast(
          msg: "Authentication successful",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: AppTheme.getSuccessColor(true),
          textColor: Colors.white,
        );

        // Save credentials if remember me is checked
        if (_rememberMe) {
          // Simulate saving to secure storage
          await Future.delayed(const Duration(milliseconds: 300));
        }

        // Show biometric prompt for first-time users
        setState(() {
          _isLoading = false;
          _showBiometricPrompt = true;
        });

        // Auto-navigate to dashboard after biometric prompt timeout
        Future.delayed(const Duration(seconds: 10), () {
          if (mounted && _showBiometricPrompt) {
            _navigateToDashboard();
          }
        });
      } else {
        // Authentication failed
        HapticFeedback.heavyImpact();

        setState(() {
          _isLoading = false;
          if (!_mockCredentials.containsKey(email)) {
            _emailError = 'Account not found. Please check your email address.';
          } else {
            _passwordError =
                'Invalid password. Please try again or reset your password.';
          }
        });

        Fluttertoast.showToast(
          msg: "Invalid credentials. Please try again.",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      // Handle network or other errors
      setState(() {
        _isLoading = false;
        _emailError =
            'Connection error. Please check your network and try again.';
      });

      Fluttertoast.showToast(
        msg: "Connection error. Please try again.",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        textColor: Colors.white,
      );
    }
  }

  /// Handle forgot password
  void _handleForgotPassword() {
    HapticFeedback.lightImpact();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'help_outline',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 6.w,
            ),
            SizedBox(width: 2.w),
            const Text('Reset Password'),
          ],
        ),
        content: const Text(
          'Password reset instructions will be sent to your registered email address. '
          'Please contact your system administrator if you need immediate assistance.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Fluttertoast.showToast(
                msg: "Password reset instructions sent to your email",
                toastLength: Toast.LENGTH_LONG,
                gravity: ToastGravity.BOTTOM,
                backgroundColor: AppTheme.getSuccessColor(true),
                textColor: Colors.white,
              );
            },
            child: const Text('Send Reset Link'),
          ),
        ],
      ),
    );
  }

  /// Handle biometric authentication setup
  void _handleBiometricEnable() async {
    HapticFeedback.selectionClick();

    // Check if biometric is available
    final bool isAvailable = await BiometricAuthService.isBiometricAvailable();
    if (!isAvailable) {
      Fluttertoast.showToast(
        msg: "Biometric authentication not available on this device",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.getWarningColor(true),
        textColor: Colors.white,
      );
      _navigateToDashboard();
      return;
    }

    // Test biometric authentication
    final bool authenticated = await BiometricAuthService.authenticateUser(
      reason: 'Please authenticate to enable biometric login',
    );

    if (authenticated) {
      // Save biometric preference to persistent storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('biometric_enabled', true);
      await prefs.setString('last_login_email', _emailController.text.trim());

      Fluttertoast.showToast(
        msg: "Biometric authentication enabled successfully",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.getSuccessColor(true),
        textColor: Colors.white,
      );

      _navigateToDashboard();
    } else {
      Fluttertoast.showToast(
        msg: "Biometric authentication failed. Please try again.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.getErrorColor(true),
        textColor: Colors.white,
      );
      _navigateToDashboard();
    }
  }

  /// Authenticate with biometric for returning users
  void _authenticateWithBiometric() async {
    // Check if biometric is available
    final bool isAvailable = await BiometricAuthService.isBiometricAvailable();
    if (!isAvailable) {
      // Biometric not available, hide prompt and show login form
      setState(() {
        _showBiometricPrompt = false;
      });
      return;
    }

    // Authenticate with biometric
    final bool authenticated = await BiometricAuthService.authenticateUser(
      reason: 'Please authenticate to access CorFA',
    );

    if (authenticated) {
      // Success - navigate to dashboard
      Fluttertoast.showToast(
        msg: "Biometric authentication successful",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.getSuccessColor(true),
        textColor: Colors.white,
      );
      _navigateToDashboard();
    } else {
      // Failed - hide prompt and show login form
      setState(() {
        _showBiometricPrompt = false;
      });
      Fluttertoast.showToast(
        msg: "Biometric authentication failed. Please login manually.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.getWarningColor(true),
        textColor: Colors.white,
      );
    }
  }

  /// Skip biometric setup
  void _handleBiometricSkip() async {
    // Save that user skipped biometric setup
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', false);
    await prefs.setString('last_login_email', _emailController.text.trim());
    
    _navigateToDashboard();
  }

  /// Navigate to dashboard
  void _navigateToDashboard() {
    setState(() {
      _showBiometricPrompt = false;
    });

    Navigator.pushReplacementNamed(context, '/dashboard');
  }

  /// Handle back button
  void _handleBackButton() {
    if (_showBiometricPrompt) {
      setState(() {
        _showBiometricPrompt = false;
      });
      return;
    }

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      // Exit app if no previous route
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_showBiometricPrompt,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBackButton();
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        body: SafeArea(
          child: Stack(
            children: [
              // Main login form
              SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: 6.w,
                  right: 6.w,
                  bottom: MediaQuery.of(context).padding.bottom + 20, // Add bottom padding for Android
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height -
                        MediaQuery.of(context).padding.top -
                        MediaQuery.of(context).padding.bottom - 20, // Account for bottom padding
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: 4.h),

                      // Security logo
                      const SecurityLogoWidget(),

                      SizedBox(height: 4.h),

                      // Login form
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.lightTheme.colorScheme.shadow
                                  .withValues(alpha: 0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Welcome text
                            Text(
                              'Welcome Back',
                              style: AppTheme.lightTheme.textTheme.headlineSmall
                                  ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color:
                                    AppTheme.lightTheme.colorScheme.onSurface,
                              ),
                            ),

                            SizedBox(height: 0.5.h),

                            Text(
                              'Sign in to your secure authentication account',
                              style: AppTheme.lightTheme.textTheme.bodyMedium
                                  ?.copyWith(
                                color: AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant,
                              ),
                            ),

                            SizedBox(height: 3.h),

                            // Email input
                            EmailInputWidget(
                              controller: _emailController,
                              onChanged: (value) => _validateForm(),
                              errorText: _emailError,
                              enabled: !_isLoading,
                            ),

                            SizedBox(height: 2.h),

                            // Password input
                            PasswordInputWidget(
                              controller: _passwordController,
                              onChanged: (value) => _validateForm(),
                              errorText: _passwordError,
                              enabled: !_isLoading,
                            ),

                            SizedBox(height: 1.h),

                            // Remember me and forgot password
                            Row(
                              children: [
                                // Remember me checkbox
                                Expanded(
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 6.w,
                                        height: 6.w,
                                        child: Checkbox(
                                          value: _rememberMe,
                                          onChanged: _isLoading
                                              ? null
                                              : (value) {
                                                  HapticFeedback.lightImpact();
                                                  setState(() {
                                                    _rememberMe =
                                                        value ?? false;
                                                  });
                                                },
                                        ),
                                      ),
                                      SizedBox(width: 2.w),
                                      Expanded(
                                        child: Text(
                                          'Remember me',
                                          style: AppTheme
                                              .lightTheme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: AppTheme.lightTheme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Forgot password link
                                TextButton(
                                  onPressed:
                                      _isLoading ? null : _handleForgotPassword,
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 2.w, vertical: 1.h),
                                  ),
                                  child: Text(
                                    'Forgot Password?',
                                    style: AppTheme
                                        .lightTheme.textTheme.bodySmall
                                        ?.copyWith(
                                      color: AppTheme
                                          .lightTheme.colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 2.h),

                            // Sign in button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isFormValid && !_isLoading
                                    ? _handleSignIn
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      AppTheme.lightTheme.colorScheme.primary,
                                  foregroundColor: Colors.white,
                                  padding:
                                      EdgeInsets.symmetric(vertical: 1.8.h),
                                  elevation: _isFormValid ? 2 : 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: _isLoading
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 5.w,
                                            height: 5.w,
                                            child:
                                                const CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                      Colors.white),
                                            ),
                                          ),
                                          SizedBox(width: 3.w),
                                          Text(
                                            'Authenticating...',
                                            style: AppTheme
                                                .lightTheme.textTheme.labelLarge
                                                ?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          CustomIconWidget(
                                            iconName: 'login',
                                            color: Colors.white,
                                            size: 5.w,
                                          ),
                                          SizedBox(width: 2.w),
                                          Text(
                                            'Sign In',
                                            style: AppTheme
                                                .lightTheme.textTheme.labelLarge
                                                ?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 4.h),

                      // Security indicators
                      Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.surface
                              .withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.lightTheme.colorScheme.outline
                                .withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildSecurityIndicator(
                                'SSL Secured', 'verified_user'),
                            _buildSecurityIndicator(
                                'Enterprise Grade', 'business'),
                            _buildSecurityIndicator(
                                '24/7 Monitoring', 'security'),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),
                    ],
                  ),
                ),
              ),

              // Biometric prompt overlay
              if (_showBiometricPrompt)
                Container(
                  color: Colors.black.withValues(alpha: 0.5),
                  child: Center(
                    child: BiometricPromptWidget(
                      onEnable: _handleBiometricEnable,
                      onSkip: _handleBiometricSkip,
                      isVisible: _showBiometricPrompt,
                      isReturningUser: _isReturningUser,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build security indicator widget
  Widget _buildSecurityIndicator(String text, String iconName) {
    return Column(
      children: [
        CustomIconWidget(
          iconName: iconName,
          color: AppTheme.getSuccessColor(true),
          size: 6.w,
        ),
        SizedBox(height: 0.5.h),
        Text(
          text,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}