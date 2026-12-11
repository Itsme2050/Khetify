import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AppAnimatedIcon extends StatefulWidget {
  final IconData icon;
  final IconData? activeIcon;
  final bool isActive;
  final Color? color;
  final Color? activeColor;
  final double size;
  final VoidCallback? onTap;

  const AppAnimatedIcon({
    super.key,
    required this.icon,
    this.activeIcon,
    this.isActive = false,
    this.color,
    this.activeColor,
    this.size = 24,
    this.onTap,
  });

  @override
  State<AppAnimatedIcon> createState() => _AppAnimatedIconState();
}

class _AppAnimatedIconState extends State<AppAnimatedIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: 400.ms,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );

    if (widget.isActive) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(AppAnimatedIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        widget.onTap?.call();
        HapticFeedback.lightImpact();
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: AnimatedSwitcher(
              duration: 300.ms,
              switchInCurve: Curves.elasticOut,
              switchOutCurve: Curves.easeInOutCubic,
              child: Icon(
                widget.isActive
                    ? (widget.activeIcon ?? widget.icon)
                    : widget.icon,
                key: ValueKey(widget.isActive),
                size: widget.size,
                color: widget.isActive
                    ? (widget.activeColor ?? Theme.of(context).colorScheme.primary)
                    : (widget.color ?? Theme.of(context).colorScheme.onSurfaceVariant),
              ).animate().scale(
                    duration: 300.ms,
                    curve: Curves.elasticOut,
                  ),
            ),
          );
        },
      ),
    );
  }
}
