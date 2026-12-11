import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:khetify/core/theme/app_colors.dart';
import 'package:khetify/core/theme/app_spacing.dart';
import 'package:khetify/core/theme/app_typography.dart';
import 'package:khetify/core/widgets/app_card.dart';
import 'package:khetify/core/widgets/app_button.dart';
import 'package:khetify/domain/models/scan_model.dart';

class ScanResultScreen extends ConsumerWidget {
  const ScanResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final result = ScanResultModel.lateBlight;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with image placeholder
              Container(
                height: 220,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      result.isHealthy
                          ? AppColors.healthyGreen
                          : AppColors.dangerRed,
                      AppColors.background,
                    ],
                    stops: const [0.0, 0.8],
                  ),
                ),
                child: Stack(
                  children: [
                    // Disease illustration
                    Center(
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          result.isHealthy
                              ? Icons.health_and_safety_rounded
                              : Icons.emergency_rounded,
                          color: Colors.white,
                          size: 56,
                        ),
                      ),
                    ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

                    // Back button
                    Positioned(
                      top: 8,
                      left: 8,
                      child: IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                        ),
                        onPressed: () => context.pop(),
                      ),
                    ),

                    // Status badge
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: result.isHealthy
                              ? AppColors.healthyGreen
                              : AppColors.dangerRed,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.fiber_manual_record,
                              size: 8,
                              color: Colors.white,
                            ),
                            AppSpacing.hGapXs,
                            Text(
                              result.isHealthy ? 'Healthy' : 'Disease Detected',
                              style: AppTypography.labelMedium.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ).animate().scale(delay: 300.ms, curve: Curves.elasticOut),
                    ),
                  ],
                ),
              ),

              // Plant name and confidence
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          result.plantName,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Text(
                          result.plantHindiName,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.vGapXs,
                    Row(
                      children: [
                        Text(
                          result.diseaseName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: result.isHealthy
                                ? AppColors.healthyGreen
                                : AppColors.dangerRed,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Text(
                          '(${result.diseaseHindiName})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ).animate().fadeIn(delay: 200.ms).slideX(),
              ),

              AppSpacing.vGapMd,

              // Confidence bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: _ConfidenceBar(score: result.confidenceScore),
              ),

              AppSpacing.vGapLg,

              // Tabs / Sections
              _buildSection(
                theme,
                icon: Icons.description_rounded,
                title: 'Description',
                content: result.description,
                delay: 300,
              ),
              _buildSection(
                theme,
                icon: Icons.healing_rounded,
                title: 'Symptoms',
                content: result.symptoms,
                delay: 400,
              ),
              _buildSection(
                theme,
                icon: Icons.biotech_rounded,
                title: 'Chemical Treatment',
                content: result.treatment,
                delay: 500,
              ),
              _buildSection(
                theme,
                icon: Icons.eco_rounded,
                title: 'Organic Treatment',
                content: result.organicTreatment,
                delay: 600,
                color: AppColors.healthyGreen,
              ),
              _buildSection(
                theme,
                icon: Icons.shield_rounded,
                title: 'Prevention',
                content: result.prevention,
                delay: 700,
                color: AppColors.tertiary,
              ),

              AppSpacing.vGapLg,

              // Action buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  children: [
                    AppButton(
                      label: '💬 Ask AI About This',
                      onPressed: () {
                        context.push('/chat');
                      },
                      icon: Icons.psychology_rounded,
                    ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.2),
                    AppSpacing.vGapSm,
                    AppButton(
                      label: '📋 Save to History',
                      onPressed: () {},
                      variant: AppButtonVariant.outline,
                      icon: Icons.bookmark_outline_rounded,
                    ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.2),
                  ],
                ),
              ),

              AppSpacing.vGapXxl,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String content,
    required int delay,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: AppCard(
        animate: true,
        animationDelay: delay,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: color ?? theme.colorScheme.primary),
                AppSpacing.hGapSm,
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color ?? theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            AppSpacing.vGapSm,
            Text(
              content,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfidenceBar extends StatelessWidget {
  final double score;

  const _ConfidenceBar({required this.score});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score / 100),
      duration: 1.s,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Detection Confidence',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  '${(value * 100).toStringAsFixed(1)}%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: value > 0.8
                        ? AppColors.healthyGreen
                        : value > 0.6
                            ? AppColors.accent
                            : AppColors.dangerRed,
                  ),
                ),
              ],
            ),
            AppSpacing.vGapSm,
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: theme.colorScheme.surfaceVariant,
                valueColor: AlwaysStoppedAnimation<Color>(
                  value > 0.8
                      ? AppColors.healthyGreen
                      : value > 0.6
                          ? AppColors.accent
                          : AppColors.dangerRed,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
