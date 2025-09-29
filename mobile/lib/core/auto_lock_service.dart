import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AutoLockService {
  static AutoLockService? _instance;
  static AutoLockService get instance => _instance ??= AutoLockService._();
  
  AutoLockService._();

  Timer? _autoLockTimer;
  Duration _autoLockDuration = const Duration(minutes: 5);
  bool _isEnabled = true;
  VoidCallback? _onAutoLock;

  void initialize({required VoidCallback onAutoLock}) {
    _onAutoLock = onAutoLock;
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final autoLockTime = prefs.getString('auto_lock_time') ?? '5 minutes';
    _isEnabled = prefs.getBool('auto_lock_enabled') ?? true;
    
    _updateDuration(autoLockTime);
  }

  void _updateDuration(String timeString) {
    switch (timeString) {
      case 'Immediately':
        _autoLockDuration = const Duration(seconds: 0);
        break;
      case '1 minute':
        _autoLockDuration = const Duration(minutes: 1);
        break;
      case '5 minutes':
        _autoLockDuration = const Duration(minutes: 5);
        break;
      case '15 minutes':
        _autoLockDuration = const Duration(minutes: 15);
        break;
      case '30 minutes':
        _autoLockDuration = const Duration(minutes: 30);
        break;
      case 'Never':
        _isEnabled = false;
        break;
      default:
        _autoLockDuration = const Duration(minutes: 5);
    }
  }

  void startTimer() {
    if (!_isEnabled) return;
    
    _autoLockTimer?.cancel();
    _autoLockTimer = Timer(_autoLockDuration, () {
      _performAutoLock();
    });
  }

  void resetTimer() {
    if (!_isEnabled) return;
    startTimer();
  }

  void stopTimer() {
    _autoLockTimer?.cancel();
  }

  void updateSettings(String autoLockTime) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auto_lock_time', autoLockTime);
    
    _updateDuration(autoLockTime);
    
    if (_isEnabled) {
      resetTimer();
    } else {
      stopTimer();
    }
  }

  void _performAutoLock() {
    _onAutoLock?.call();
  }

  void dispose() {
    _autoLockTimer?.cancel();
  }

  // Getters for UI
  bool get isEnabled => _isEnabled;
  Duration get duration => _autoLockDuration;
  String get timeString {
    if (!_isEnabled) return 'Never';
    if (_autoLockDuration.inSeconds == 0) return 'Immediately';
    if (_autoLockDuration.inMinutes == 1) return '1 minute';
    if (_autoLockDuration.inMinutes == 5) return '5 minutes';
    if (_autoLockDuration.inMinutes == 15) return '15 minutes';
    if (_autoLockDuration.inMinutes == 30) return '30 minutes';
    return '5 minutes';
  }
}
