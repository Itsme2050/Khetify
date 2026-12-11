import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:khetify/core/theme/app_spacing.dart';

enum AppButtonVariant { primary, secondary, outline, text, danger }

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool isDisabled;
  final bool fullWidth;
  final double? width;
  final double height;
  final double borderRadius;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.isDisabled = false,
    this.fullWidth = true,
    this.width,
    this.height = AppSpacing.buttonHeight,
    this.borderRadius = AppSpacing.radiusMd,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: 200.ms,
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Color _resolveBackground(BuildContext context) {
    final theme = Theme.of(context);
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return theme.colorScheme.primary;
      case AppButtonVariant.secondary:
        return theme.colorScheme.secondary;
      case AppButtonVariant.outline:
        return Colors.transparent;
      case AppButtonVariant.text:
        return Colors.transparent;
      case AppButtonVariant.danger:
        return theme.colorScheme.error;
    }
  }

  Color _resolveForeground(BuildContext context) {
    final theme = Theme.of(context);
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return theme.colorScheme.onPrimary;
      case AppButtonVariant.secondary:
        return theme.colorScheme.onSecondary;
      case AppButtonVariant.outline:
        return theme.colorScheme.primary;
      case AppButtonVariant.text:
        return theme.colorScheme.primary;
      case AppButtonVariant.danger:
        return theme.colorScheme.onError;
    }
  }

  BorderSide? _resolveBorder(BuildContext context) {
    final theme = Theme.of(context);
    if (widget.variant == AppButtonVariant.outline) {
      return BorderSide(color: theme.colorScheme.primary, width: 1.5);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.isDisabled || widget.isLoading;
    final foregroundColor = _resolveForeground(context);
    final backgroundColor = _resolveBackground(context);
    final borderSide = _resolveBorder(context);

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _isPressed ? _pulseAnimation.value : 1.0,
          child: Opacity(
            opacity: isDisabled ? 0.5 : 1.0,
            child: SizedBox(
              width: widget.fullWidth
                  ? double.infinity
                  : widget.width,
              height: widget.height,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: isDisabled
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          widget.onPressed?.call();
                        },
                  onHighlightChanged: (pressed) {
                    setState(() => _isPressed = pressed);
                    if (pressed) {
                      _pulseController.forward();
                    } else {
                      _pulseController.reverse();
                    }
                  },
                  customBorder: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                      border: borderSide != null
                          ? Border.all(
                              color: borderSide.color,
                              width: borderSide.width,
                            )
                          : null,
                      boxShadow: widget.variant == AppButtonVariant.primary &&
                              !isDisabled
                          ? [
                              BoxShadow(
                                color: backgroundColor.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: widget.isLoading
                          ? _buildLoadingIndicator(foregroundColor)
                          : _buildLabel(foregroundColor),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingIndicator(Color color) {
    return AnimatedSwitcher(
      duration: 200.ms,
      child: SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ).animate().fadeIn(duration: 200.ms),
      ),
    );
  }

  Widget _buildLabel(Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: 20, color: color),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (widget.trailingIcon != null) ...[
          const SizedBox(width: 8),
          Icon(widget.trailingIcon, size: 20, color: color),
        ],
      ],
    );
  }
}
