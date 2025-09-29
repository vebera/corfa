import 'package:flutter/material.dart';
import '../core/auto_lock_service.dart';

class AutoLockWrapper extends StatefulWidget {
  final Widget child;

  const AutoLockWrapper({
    super.key,
    required this.child,
  });

  @override
  State<AutoLockWrapper> createState() => _AutoLockWrapperState();
}

class _AutoLockWrapperState extends State<AutoLockWrapper> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    // Initialize auto-lock service
    AutoLockService.instance.initialize(
      onAutoLock: _handleAutoLock,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AutoLockService.instance.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        // App came to foreground - start auto-lock timer
        AutoLockService.instance.startTimer();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        // App went to background - stop timer
        AutoLockService.instance.stopTimer();
        break;
      case AppLifecycleState.hidden:
        break;
    }
  }

  void _handleAutoLock() {
    // Navigate to login screen when auto-lock triggers
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login-screen',
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Reset auto-lock timer on any user interaction
        AutoLockService.instance.resetTimer();
      },
      onPanStart: (_) {
        // Reset auto-lock timer on any user interaction
        AutoLockService.instance.resetTimer();
      },
      child: widget.child,
    );
  }
}
