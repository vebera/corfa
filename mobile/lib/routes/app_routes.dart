import 'package:flutter/material.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/account_settings/account_settings.dart';
import '../presentation/dashboard/dashboard.dart';
import '../presentation/onboarding_flow/onboarding_flow.dart';
import '../presentation/authentication_request/authentication_request.dart';
import '../presentation/connections/connections.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String splash = '/splash-screen';
  static const String login = '/login-screen';
  static const String accountSettings = '/account-settings';
  static const String dashboard = '/dashboard';
  static const String onboardingFlow = '/onboarding-flow';
  static const String authenticationRequest = '/authentication-request';
  static const String connections = '/connections';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    splash: (context) => const SplashScreen(),
    login: (context) => const LoginScreen(),
    accountSettings: (context) => const AccountSettings(),
    dashboard: (context) => const Dashboard(),
    onboardingFlow: (context) => const OnboardingFlow(),
    authenticationRequest: (context) => const AuthenticationRequest(),
    connections: (context) => const ConnectionsPage(),
    // TODO: Add your other routes here
  };
}
