import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Password input widget with enterprise security requirements
/// Provides visibility toggle and complexity validation
class PasswordInputWidget extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final String? errorText;
  final bool enabled;

  const PasswordInputWidget({
    super.key,
    required this.controller,
    required this.onChanged,
    this.errorText,
    this.enabled = true,
  });

  @override
  State<PasswordInputWidget> createState() => _PasswordInputWidgetState();
}

class _PasswordInputWidgetState extends State<PasswordInputWidget> {
  bool _isObscured = true;
  bool _hasInteracted = false;
  bool _meetsRequirements = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_validatePassword);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_validatePassword);
    super.dispose();
  }

  void _validatePassword() {
    final password = widget.controller.text;

    setState(() {
      _meetsRequirements = _checkPasswordComplexity(password);
      if (!_hasInteracted && password.isNotEmpty) {
        _hasInteracted = true;
      }
    });
  }

  bool _checkPasswordComplexity(String password) {
    if (password.length < 8) return false;

    // Check for at least one uppercase letter
    if (!RegExp(r'[A-Z]').hasMatch(password)) return false;

    // Check for at least one lowercase letter
    if (!RegExp(r'[a-z]').hasMatch(password)) return false;

    // Check for at least one digit
    if (!RegExp(r'[0-9]').hasMatch(password)) return false;

    // Check for at least one special character
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) return false;

    return true;
  }

  void _togglePasswordVisibility() {
    HapticFeedback.lightImpact();
    setState(() {
      _isObscured = !_isObscured;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null ||
        (_hasInteracted &&
            !_meetsRequirements &&
            widget.controller.text.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Password input field
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppTheme.lightTheme.colorScheme.shadow
                    .withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: widget.controller,
            enabled: widget.enabled,
            obscureText: _isObscured,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            autofillHints: const [AutofillHints.password],
            onChanged: (value) {
              widget.onChanged(value);
              if (!_hasInteracted) {
                setState(() => _hasInteracted = true);
              }
            },
            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
              letterSpacing: _isObscured ? 2.0 : 0.5,
            ),
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Enter your secure password',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'lock',
                  color: hasError
                      ? AppTheme.lightTheme.colorScheme.error
                      : _meetsRequirements
                          ? AppTheme.getSuccessColor(true)
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 5.w,
                ),
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Password strength indicator
                  if (_hasInteracted && widget.controller.text.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(right: 1.w),
                      child: CustomIconWidget(
                        iconName: _meetsRequirements ? 'check_circle' : 'error',
                        color: _meetsRequirements
                            ? AppTheme.getSuccessColor(true)
                            : AppTheme.lightTheme.colorScheme.error,
                        size: 4.w,
                      ),
                    ),
                  // Visibility toggle
                  IconButton(
                    onPressed:
                        widget.enabled ? _togglePasswordVisibility : null,
                    icon: CustomIconWidget(
                      iconName: _isObscured ? 'visibility' : 'visibility_off',
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 5.w,
                    ),
                    tooltip: _isObscured ? 'Show password' : 'Hide password',
                  ),
                ],
              ),
              filled: true,
              fillColor: widget.enabled
                  ? AppTheme.lightTheme.colorScheme.surface
                  : AppTheme.lightTheme.colorScheme.surface
                      .withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppTheme.lightTheme.colorScheme.outline,
                  width: 1.5,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _meetsRequirements
                      ? AppTheme.getSuccessColor(true).withValues(alpha: 0.5)
                      : AppTheme.lightTheme.colorScheme.outline,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: hasError
                      ? AppTheme.lightTheme.colorScheme.error
                      : AppTheme.lightTheme.colorScheme.primary,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppTheme.lightTheme.colorScheme.error,
                  width: 1.5,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppTheme.lightTheme.colorScheme.error,
                  width: 2,
                ),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.w,
                vertical: 1.5.h,
              ),
            ),
          ),
        ),

        // Error message or password requirements
        if (hasError) ...[
          SizedBox(height: 1.h),
          Padding(
            padding: EdgeInsets.only(left: 2.w),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'warning',
                  color: AppTheme.lightTheme.colorScheme.error,
                  size: 4.w,
                ),
                SizedBox(width: 1.w),
                Expanded(
                  child: Text(
                    widget.errorText ??
                        'Password must be at least 8 characters with uppercase, lowercase, number, and special character',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else if (_hasInteracted &&
            widget.controller.text.isNotEmpty &&
            !_meetsRequirements) ...[
          SizedBox(height: 1.h),
          Padding(
            padding: EdgeInsets.only(left: 2.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Password Requirements:',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 0.5.h),
                _buildRequirement('At least 8 characters',
                    widget.controller.text.length >= 8),
                _buildRequirement('Uppercase letter',
                    RegExp(r'[A-Z]').hasMatch(widget.controller.text)),
                _buildRequirement('Lowercase letter',
                    RegExp(r'[a-z]').hasMatch(widget.controller.text)),
                _buildRequirement('Number',
                    RegExp(r'[0-9]').hasMatch(widget.controller.text)),
                _buildRequirement(
                    'Special character',
                    RegExp(r'[!@#$%^&*(),.?":{}|<>]')
                        .hasMatch(widget.controller.text)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRequirement(String text, bool isMet) {
    return Padding(
      padding: EdgeInsets.only(bottom: 0.2.h),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: isMet ? 'check' : 'close',
            color: isMet
                ? AppTheme.getSuccessColor(true)
                : AppTheme.lightTheme.colorScheme.error,
            size: 3.w,
          ),
          SizedBox(width: 1.w),
          Text(
            text,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: isMet
                  ? AppTheme.getSuccessColor(true)
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
