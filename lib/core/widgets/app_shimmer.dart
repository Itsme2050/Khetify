import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:khetify/core/theme/app_spacing.dart';

class AppShimmer extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  const AppShimmer({
    super.key,
    this.width,
    this.height,
    this.borderRadius = AppSpacing.radiusSm,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
      ),
      child: Shimmer.fromColors(
        baseColor: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
        highlightColor: isDark ? Colors.grey.shade600 : Colors.grey.shade100,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class AppShimmerCard extends StatelessWidget {
  final double? height;
  final EdgeInsetsGeometry padding;

  const AppShimmerCard({
    super.key,
    this.height,
    this.padding = AppSpacing.cardPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Container(
        height: height ?? 120,
        padding: padding,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppShimmer(width: 150, height: 16),
            AppSpacing.vGapSm,
            AppShimmer(width: double.infinity, height: 12),
            AppSpacing.vGapSm,
            AppShimmer(width: 200, height: 12),
          ],
        ),
      ),
    );
  }
}

class AppShimmerList extends StatelessWidget {
  final int itemCount;
  final double itemHeight;

  const AppShimmerList({
    super.key,
    this.itemCount = 5,
    this.itemHeight = 120,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: itemCount,
      separatorBuilder: (_, __) => AppSpacing.vGapMd,
      itemBuilder: (context, index) {
        return AppShimmerCard(
          height: itemHeight,
        ).animate().fadeIn(
              delay: (index * 100).ms,
              duration: 300.ms,
            );
      },
    );
  }
}
