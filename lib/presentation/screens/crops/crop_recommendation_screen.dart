import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/theme/app_colors.dart';
import 'package:khetify/core/theme/app_spacing.dart';
import 'package:khetify/core/theme/app_typography.dart';
import 'package:khetify/core/widgets/app_card.dart';
import 'package:khetify/core/widgets/connectivity_indicator.dart';
import 'package:khetify/domain/models/crop_model.dart';

class CropRecommendationScreen extends ConsumerStatefulWidget {
  const CropRecommendationScreen({super.key});

  @override
  State<CropRecommendationScreen> createState() => _CropRecommendationScreenState();
}

class _CropRecommendationScreenState extends ConsumerState<CropRecommendationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _filterController;
  String _selectedSeason = 'All';
  final List<String> _seasons = ['All', 'Kharif', 'Rabi', 'Annual'];

  @override
  void initState() {
    super.initState();
    _filterController = AnimationController(
      vsync: this,
      duration: 300.ms,
    );
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredCrops = _selectedSeason == 'All'
        ? CropModel.samples
        : CropModel.samples.where((c) => c.season == _selectedSeason).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(theme),
            AppSpacing.vGapSm,

            // Season filter
            _buildFilterChips(theme),
            AppSpacing.vGapMd,

            // Stats row
            _buildStatsRow(theme),
            AppSpacing.vGapMd,

            // Crop list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                physics: const BouncingScrollPhysics(),
                itemCount: filteredCrops.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index < filteredCrops.length - 1 ? AppSpacing.md : 0,
                    ),
                    child: _buildCropCard(theme, filteredCrops[index], index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).pop(),
            splashRadius: 20,
          ),
          const Spacer(),
          Text(
            'Crop Recommendation',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 4),
          const ConnectivityIndicator(),
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: () {},
            splashRadius: 20,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildFilterChips(ThemeData theme) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        children: _seasons.map((season) {
          final isSelected = season == _selectedSeason;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedSeason = season);
                HapticFeedback.lightImpact();
                _filterController.reset();
                _filterController.forward();
              },
              child: AnimatedContainer(
                duration: 300.ms,
                curve: Curves.easeInOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : theme.colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    season,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isSelected ? Colors.white : theme.colorScheme.onSurfaceVariant,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatsRow(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          _buildStatCard(theme, Icons.eco_rounded, '${CropModel.samples.length}', 'Total Crops', AppColors.primary),
          AppSpacing.hGapSm,
          _buildStatCard(theme, Icons.wb_sunny_rounded, 'Kharif', 'Season', AppColors.accent),
          AppSpacing.hGapSm,
          _buildStatCard(theme, Icons.ac_unit_rounded, 'Rabi', 'Season', AppColors.infoBlue),
        ],
      ),
    );
  }

  Widget _buildStatCard(ThemeData theme, IconData icon, String value, String label, Color color) {
    return Expanded(
      child: _AnimatedStatCard(
        icon: icon,
        value: value,
        label: label,
        color: color,
      ),
    );
  }

  Widget _buildCropCard(ThemeData theme, CropModel crop, int index) {
    // Assign random confidence for demo
    final confidence = 75.0 + Random().nextDouble() * 20;

    return AppCard(
      animate: true,
      animationDelay: index * 100,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => _showCropDetail(crop),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  // Crop icon
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        _getCropEmoji(crop.name),
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
                  ),
                  AppSpacing.hGapSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              crop.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            AppSpacing.hGapXs,
                            Text(
                              crop.hindiName,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            _buildTag(theme, crop.season, AppColors.accent),
                            AppSpacing.hGapXs,
                            _buildTag(theme, crop.soilType, AppColors.tertiary),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Confidence score
                  Column(
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: confidence / 100),
                        duration: 1.s + (index * 100).ms,
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return SizedBox(
                            width: 44,
                            height: 44,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: value,
                                  strokeWidth: 3,
                                  backgroundColor: theme.colorScheme.surfaceVariant,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    value > 0.85
                                        ? AppColors.healthyGreen
                                        : value > 0.75
                                            ? AppColors.accent
                                            : AppColors.dangerRed,
                                  ),
                                ),
                                Text(
                                  '${(value * 100).round()}%',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              AppSpacing.vGapSm,

              // Info chips
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  _infoChip(theme, Icons.calendar_today_rounded, '${crop.growingDays} days'),
                  _infoChip(theme, Icons.thermostat_rounded, '${crop.minTemperature}-${crop.maxTemperature}°C'),
                  _infoChip(theme, Icons.water_drop_rounded, '${crop.waterRequirement}mm'),
                  _infoChip(theme, Icons.monetization_on_rounded, '₹${crop.marketPricePerKg}/kg'),
                ],
              ),
              AppSpacing.vGapSm,

              // Description
              Text(
                crop.description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(ThemeData theme, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
          fontSize: 10,
        ),
      ),
    );
  }

  Widget _infoChip(ThemeData theme, IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: theme.colorScheme.onSurfaceVariant),
        AppSpacing.hGapXs,
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  String _getCropEmoji(String cropName) {
    switch (cropName) {
      case 'Rice':
        return '🌾';
      case 'Wheat':
        return '🌾';
      case 'Cotton':
        return '🌿';
      case 'Sugarcane':
        return '🎋';
      case 'Tomato':
        return '🍅';
      case 'Onion':
        return '🧅';
      case 'Potato':
        return '🥔';
      case 'Groundnut':
        return '🥜';
      default:
        return '🌱';
    }
  }

  void _showCropDetail(CropModel crop) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                AppSpacing.vGapLg,

                // Crop header
                Row(
                  children: [
                    Text(_getCropEmoji(crop.name), style: const TextStyle(fontSize: 48)),
                    AppSpacing.hGapMd,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                crop.name,
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              AppSpacing.hGapSm,
                              Text(
                                crop.hindiName,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            crop.localName,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                AppSpacing.vGapLg,

                // Details grid
                _buildDetailRow('Season', crop.season, Icons.wb_sunny_rounded),
                _buildDetailRow('Soil Type', crop.soilType, Icons.terrain_rounded),
                _buildDetailRow('Growing Days', '${crop.growingDays} days', Icons.calendar_today_rounded),
                _buildDetailRow('Temperature', '${crop.minTemperature}°C - ${crop.maxTemperature}°C', Icons.thermostat_rounded),
                _buildDetailRow('Rainfall', '${crop.minRainfall}mm - ${crop.maxRainfall}mm', Icons.water_drop_rounded),
                _buildDetailRow('Water Need', '${crop.waterRequirement}mm per season', Icons.opacity_rounded),
                _buildDetailRow('Est. Yield', '${crop.estimatedYieldPerAcre} kg/acre', Icons.bar_chart_rounded),
                _buildDetailRow('Market Price', '₹${crop.marketPricePerKg}/kg', Icons.monetization_on_rounded),

                AppSpacing.vGapLg,
                Text(
                  'Growing Tips',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                AppSpacing.vGapSm,
                Text(
                  crop.tips,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                  ),
                ),

                AppSpacing.vGapLg,
                Text(
                  'Common Diseases',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                AppSpacing.vGapSm,
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: crop.diseases.map((disease) {
                    return Chip(
                      avatar: const Icon(Icons.warning_amber_rounded, size: 16),
                      label: Text(disease),
                      backgroundColor: AppColors.dangerRed.withOpacity(0.05),
                    );
                  }).toList(),
                ),

                AppSpacing.vGapXxl,
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          AppSpacing.hGapSm,
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedStatCard extends StatefulWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _AnimatedStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  State<_AnimatedStatCard> createState() => _AnimatedStatCardState();
}

class _AnimatedStatCardState extends State<_AnimatedStatCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: 600.ms,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: AppCard(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Column(
              children: [
                Icon(widget.icon, size: 20, color: widget.color),
                AppSpacing.vGapSm,
                Text(
                  widget.value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
