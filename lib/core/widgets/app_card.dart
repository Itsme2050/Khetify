import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:khetify/core/theme/app_spacing.dart';

class AppCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double? width;
  final double elevation;
  final double borderRadius;
  final Color? color;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool hasShadow;
  final bool animate;
  final int animationDelay;
  final Duration animationDuration;
  final EdgeInsetsGeometry? margin;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.height,
    this.width,
    this.elevation = AppSpacing.cardElevation,
    this.borderRadius = AppSpacing.radiusMd,
    this.color,
    this.onTap,
    this.onLongPress,
    this.hasShadow = true,
    this.animate = true,
    this.animationDelay = 0,
    this.animationDuration = 400.ms,
    this.margin,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: 200.ms,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
    _elevationAnimation = Tween<double>(begin: widget.elevation, end: widget.elevation + 4).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = widget.color ?? theme.cardTheme.color ?? theme.colorScheme.surface;

    Widget card = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _isPressed ? 0.97 : (_isHovered ? _scaleAnimation.value : 1.0),
          child: Card(
            elevation: _isHovered && widget.onTap != null
                ? _elevationAnimation.value
                : widget.elevation,
            margin: widget.margin ?? EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
            ),
            color: cardColor,
            child: InkWell(
              onTap: widget.onTap,
              onLongPress: widget.onLongPress,
              onHighlightChanged: (pressed) {
                setState(() => _isPressed = pressed);
                if (pressed) {
                  HapticFeedback.selectionClick();
                }
              },
              borderRadius: BorderRadius.circular(widget.borderRadius),
              child: Container(
                height: widget.height,
                width: widget.width,
                padding: widget.padding ?? AppSpacing.cardPadding,
                child: widget.child,
              ),
            ),
          ),
        );
      },
    );

    if (widget.animate) {
      card = card.animate(delay: widget.animationDelay.ms).fadeIn(
            duration: widget.animationDuration,
            curve: Curves.easeOutCubic,
          ).slideX(
            begin: 0.1,
            duration: widget.animationDuration,
            curve: Curves.easeOutCubic,
          );
    }

    return card;
  }
}
