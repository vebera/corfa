import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SlideToApproveWidget extends StatefulWidget {
  final VoidCallback onApprove;
  final VoidCallback onDeny;
  final bool isLoading;

  const SlideToApproveWidget({
    super.key,
    required this.onApprove,
    required this.onDeny,
    this.isLoading = false,
  });

  @override
  State<SlideToApproveWidget> createState() => _SlideToApproveWidgetState();
}

class _SlideToApproveWidgetState extends State<SlideToApproveWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _scaleAnimation;
  
  double _dragPosition = 0.0;
  bool _isDragging = false;
  bool _isApproved = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _slideAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isApproved || widget.isLoading) return;
    
    setState(() {
      _isDragging = true;
      _dragPosition += details.delta.dx;
      _dragPosition = _dragPosition.clamp(0.0, _getMaxDragDistance());
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isApproved || widget.isLoading) return;
    
    setState(() {
      _isDragging = false;
    });

    // Check if dragged far enough to approve
    if (_dragPosition >= _getMaxDragDistance() * 0.8) {
      _approveRequest();
    } else {
      // Snap back to start
      _resetPosition();
    }
  }

  void _approveRequest() {
    setState(() {
      _isApproved = true;
    });
    
    HapticFeedback.heavyImpact();
    widget.onApprove();
  }

  void _resetPosition() {
    setState(() {
      _dragPosition = 0.0;
    });
  }

  double _getMaxDragDistance() {
    return 80.w - 20.w - 4.w; // Total width - button width - margins
  }

  double _getSlideProgress() {
    return (_dragPosition / _getMaxDragDistance()).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final slideProgress = _getSlideProgress();

    return Container(
      height: 12.h,
      margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
      child: Stack(
        children: [
          // Background track
          Container(
            width: double.infinity,
            height: 12.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  colorScheme.surfaceVariant.withValues(alpha: 0.2),
                  colorScheme.surfaceVariant.withValues(alpha: 0.4),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: colorScheme.outline.withValues(alpha: 0.15),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                'Slide to Approve Request',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          
          // Progress fill
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: _dragPosition + 20.w,
            height: 12.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  AppTheme.getSuccessColor(theme.brightness == Brightness.light),
                  AppTheme.getSuccessColor(theme.brightness == Brightness.light)
                      .withValues(alpha: 0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          
          // Sliding button
          AnimatedPositioned(
            duration: _isDragging ? Duration.zero : const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            left: _dragPosition,
            child: GestureDetector(
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
                child: AnimatedScale(
                scale: _isDragging ? 1.1 : 1.0,
                duration: const Duration(milliseconds: 150),
                child: Container(
                  width: 20.w,
                  height: 12.h,
                  decoration: BoxDecoration(
                    gradient: _isApproved 
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppTheme.getSuccessColor(theme.brightness == Brightness.light),
                              AppTheme.getSuccessColor(theme.brightness == Brightness.light).withValues(alpha: 0.8),
                            ],
                          )
                        : LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              colorScheme.surface,
                              colorScheme.surfaceVariant.withValues(alpha: 0.5),
                            ],
                          ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: _isApproved 
                          ? AppTheme.getSuccessColor(theme.brightness == Brightness.light).withValues(alpha: 0.3)
                          : colorScheme.outline.withValues(alpha: 0.2),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.shadow.withValues(alpha: 0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                      BoxShadow(
                        color: colorScheme.shadow.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _isApproved
                      ? Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 26,
                        )
                      : Icon(
                          Icons.double_arrow_rounded,
                          color: colorScheme.primary,
                          size: 22,
                        ),
                ),
              ),
            ),
          ),
          
          // Deny button (fixed position on the right)
          Positioned(
            right: 2.w,
            top: 1.h,
              child: GestureDetector(
              onTap: widget.isLoading ? null : widget.onDeny,
              child: Container(
                width: 10.w,
                height: 10.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.error.withValues(alpha: 0.1),
                      colorScheme.error.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: colorScheme.error.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.error.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.close_rounded,
                  color: colorScheme.error,
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
