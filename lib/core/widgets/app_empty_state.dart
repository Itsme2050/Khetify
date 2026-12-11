import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:khetify/core/theme/app_spacing.dart';
import 'package:khetify/core/widgets/app_button.dart';

class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? iconColor;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated Icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: (iconColor ?? theme.colorScheme.primary).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 48,
                color: iconColor ?? theme.colorScheme.primary,
              ),
            ).animate().scale(
                  duration: 600.ms,
                  curve: Curves.elasticOut,
                  delay: 200.ms,
                ).then().shake(duration: 400.ms),

            AppSpacing.vGapLg,

            // Title
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(
                  duration: 400.ms,
                  delay: 400.ms,
                ).slideY(begin: 0.1, duration: 400.ms, curve: Curves.easeOutCubic),

            if (subtitle != null) ...[
              AppSpacing.vGapSm,
              Text(
                subtitle!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(
                    duration: 400.ms,
                    delay: 600.ms,
                  ).slideY(begin: 0.1, duration: 400.ms, curve: Curves.easeOutCubic),
            ],

            if (actionLabel != null && onAction != null) ...[
              AppSpacing.vGapLg,
              AppButton(
                label: actionLabel!,
                onPressed: onAction,
                icon: Icons.add_rounded,
                variant: AppButtonVariant.primary,
              ).animate().fadeIn(
                    duration: 400.ms,
                    delay: 800.ms,
                  ).slideY(begin: 0.2, duration: 400.ms, curve: Curves.easeOutCubic),
            ],
          ],
        ),
      ),
    );
  }
}
