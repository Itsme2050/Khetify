import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:khetify/core/theme/app_colors.dart';
import 'package:khetify/core/theme/app_spacing.dart';
import 'package:khetify/core/theme/app_typography.dart';
import 'package:khetify/core/widgets/app_card.dart';
import 'package:khetify/core/widgets/app_bottom_nav.dart';
import 'package:khetify/core/widgets/offline_banner.dart';
import 'package:khetify/core/widgets/connectivity_indicator.dart';
import 'package:khetify/domain/models/weather_model.dart';
import 'package:khetify/presentation/providers/weather_provider.dart';
import 'package:khetify/presentation/providers/scan_provider.dart';
import 'package:khetify/presentation/providers/calendar_provider.dart';
import 'package:khetify/presentation/providers/settings_provider.dart';
import 'package:khetify/presentation/providers/connectivity_provider.dart';
import 'package:khetify/domain/models/calendar_model.dart';
import 'package:khetify/domain/models/scan_model.dart';
import 'package:khetify/core/utils/app_utils.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentNavIndex = 0;

  final List<_QuickAction> _quickActions = [
    _QuickAction(
      icon: Icons.qr_code_scanner_rounded,
      label: 'Scan Plant',
      color: AppColors.primary,
      route: '/scan',
    ),
    _QuickAction(
      icon: Icons.psychology_rounded,
      label: 'AI Chat',
      color: AppColors.tertiary,
      route: '/chat',
    ),
    _QuickAction(
      icon: Icons.eco_rounded,
      label: 'Crop Guide',
      color: AppColors.accent,
      route: '/crops',
    ),
    _QuickAction(
      icon: Icons.cloud_rounded,
      label: 'Weather',
      color: AppColors.infoBlue,
      route: '/weather',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weatherAsync = ref.watch(weatherProvider);
    final upcomingTasks = ref.watch(calendarProvider.notifier).getUpcomingTasks(7);
    final scanHistory = ref.watch(scanHistoryProvider);
    final profile = ref.watch(profileProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Offline status banner
            const OfflineBanner(),

            // Main scrollable content
            Expanded(
              child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(weatherProvider.notifier).refreshWeather();
          },
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(theme, profile),
                AppSpacing.vGapLg,

                // Weather Card
                weatherAsync.when(
                  data: (weather) => _buildWeatherCard(theme, weather),
                  loading: () => _buildWeatherSkeleton(theme),
                  error: (_, __) => _buildWeatherCard(theme, WeatherModel.sample),
                ),
                AppSpacing.vGapLg,

                // Quick Actions
                _buildSectionTitle(theme, 'Quick Actions'),
                AppSpacing.vGapMd,
                _buildQuickActions(theme),
                AppSpacing.vGapLg,

                // Upcoming Tasks
                if (upcomingTasks.isNotEmpty) ...[
                  _buildSectionTitle(theme, 'Upcoming Tasks'),
                  AppSpacing.vGapMd,
                  _buildUpcomingTasks(theme, upcomingTasks),
                  AppSpacing.vGapLg,
                ],

                // Recent Scans
                if (scanHistory.isNotEmpty) ...[
                  _buildSectionTitle(theme, 'Recent Scans'),
                  AppSpacing.vGapMd,
                  _buildRecentScans(theme, scanHistory),
                  AppSpacing.vGapLg,
                ],

                // Farming Tips Banner
                _buildFarmingTipBanner(theme),
                AppSpacing.vGapXxl,
              ],
            ),
          ),
        ),
      ],
    ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          setState(() => _currentNavIndex = index);
          switch (index) {
            case 0:
              break;
            case 1:
              context.push('/scan');
              break;
            case 2:
              context.push('/chat');
              break;
            case 3:
              context.push('/calendar');
              break;
            case 4:
              context.push('/profile');
              break;
          }
        },
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, ProfileState profile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${profile.name} 👋',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            AppSpacing.vGapXs,
            Text(
              'Ready to grow your farm today?',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        Row(
          children: [
            // Connectivity status
            const ConnectivityIndicator(),
            AppSpacing.hGapSm,
            // Notification bell
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.notifications_outlined, size: 22),
                onPressed: () {},
                splashRadius: 20,
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, curve: Curves.easeOutCubic);
  }

  Widget _buildWeatherCard(ThemeData theme, WeatherModel weather) {
    return AppCard(
      padding: AppSpacing.cardPadding,
      animate: true,
      animationDelay: 100,
      child: InkWell(
        onTap: () => context.push('/weather'),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Row(
          children: [
            // Weather icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.sunnyOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _getWeatherIcon(weather.condition),
                color: AppColors.sunnyOrange,
                size: 32,
              ),
            ),
            AppSpacing.hGapMd,
            // Temperature
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weather.temperature.round().toString(),
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                    ),
                    Text(
                      '°C',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Text(
                  weather.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Weather details
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _weatherDetail(theme, Icons.water_drop_rounded, '${weather.humidity}%'),
                AppSpacing.vGapXs,
                _weatherDetail(theme, Icons.air_rounded, '${weather.windSpeed.round()} km/h'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _weatherDetail(ThemeData theme, IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
        AppSpacing.hGapXs,
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherSkeleton(ThemeData theme) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          AppSpacing.hGapMd,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              AppSpacing.vGapSm,
              Container(
                width: 100,
                height: 16,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        TextButton(
          onPressed: () {},
          child: const Text('See All'),
        ),
      ],
    );
  }

  Widget _buildQuickActions(ThemeData theme) {
    return Row(
      children: _quickActions.map((action) {
        final index = _quickActions.indexOf(action);
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: index == 0 ? 0 : 6,
              right: index == _quickActions.length - 1 ? 0 : 6,
            ),
            child: _QuickActionCard(action: action, index: index),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildUpcomingTasks(ThemeData theme, List<FarmTask> tasks) {
    return Column(
      children: tasks.take(3).toList().asMap().entries.map((entry) {
        final task = entry.value;
        return Padding(
          padding: EdgeInsets.only(bottom: entry.key < 2 ? AppSpacing.sm : 0),
          child: AppCard(
            padding: const EdgeInsets.all(12),
            animate: true,
            animationDelay: 100 + entry.key * 100,
            child: Row(
              children: [
                // Category icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _getTaskCategoryColor(task.category).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      FarmTask.getCategoryIcon(task.category),
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
                AppSpacing.hGapSm,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${AppUtils.formatDate(task.date)} · ${task.cropName}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                // Priority indicator
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _getPriorityColor(task.priority),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRecentScans(ThemeData theme, List<ScanResultModel> scans) {
    return Column(
      children: scans.take(2).toList().asMap().entries.map((entry) {
        final scan = entry.value;
        return Padding(
          padding: EdgeInsets.only(bottom: entry.key < 1 ? AppSpacing.sm : 0),
          child: AppCard(
            padding: const EdgeInsets.all(12),
            animate: true,
            animationDelay: 100 + entry.key * 100,
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: scan.isHealthy
                        ? AppColors.healthyGreen.withOpacity(0.1)
                        : AppColors.dangerRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    scan.isHealthy ? Icons.health_and_safety_rounded : Icons.warning_rounded,
                    color: scan.isHealthy ? AppColors.healthyGreen : AppColors.dangerRed,
                    size: 24,
                  ),
                ),
                AppSpacing.hGapSm,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${scan.plantName} - ${scan.diseaseName}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${scan.confidenceScore.toStringAsFixed(1)}% confidence',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  AppUtils.formatRelativeTime(scan.timestamp),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFarmingTipBanner(ThemeData theme) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      animate: true,
      animationDelay: 300,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withOpacity(0.05),
              AppColors.tertiary.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('💡', style: theme.textTheme.titleLarge),
                      AppSpacing.hGapSm,
                      Text(
                        'Farming Tip',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.vGapSm,
                  Text(
                    'Apply neem cake @ 100 kg/acre\nfor better soil health and pest control.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.lightbulb_rounded,
                color: AppColors.accent,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getWeatherIcon(WeatherCondition condition) {
    switch (condition) {
      case WeatherCondition.sunny:
        return Icons.sunny;
      case WeatherCondition.cloudy:
        return Icons.cloud_rounded;
      case WeatherCondition.partlyCloudy:
        return Icons.cloudy_snowing;
      case WeatherCondition.rainy:
        return Icons.water_rounded;
      case WeatherCondition.stormy:
        return Icons.thunderstorm_rounded;
      case WeatherCondition.snowy:
        return Icons.ac_unit_rounded;
      case WeatherCondition.foggy:
        return Icons.foggy;
      case WeatherCondition.windy:
        return Icons.air_rounded;
      case WeatherCondition.night:
        return Icons.nightlight_round;
    }
  }

  Color _getTaskCategoryColor(TaskCategory category) {
    switch (category) {
      case TaskCategory.sowing:
        return AppColors.primary;
      case TaskCategory.harvesting:
        return AppColors.accent;
      case TaskCategory.irrigation:
        return AppColors.infoBlue;
      case TaskCategory.fertilization:
        return AppColors.tertiary;
      case TaskCategory.pesticide:
        return AppColors.dangerRed;
      case TaskCategory.weeding:
        return AppColors.warningYellow;
      case TaskCategory.general:
        return AppColors.onSurfaceVariant;
    }
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return AppColors.healthyGreen;
      case TaskPriority.medium:
        return AppColors.warningYellow;
      case TaskPriority.high:
        return AppColors.accent;
      case TaskPriority.urgent:
        return AppColors.dangerRed;
    }
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final String route;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.route,
  });
}

class _QuickActionCard extends ConsumerWidget {
  final _QuickAction action;
  final int index;

  const _QuickActionCard({
    required this.action,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        context.push(action.route);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: action.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(action.icon, color: action.color, size: 24),
            ),
            AppSpacing.vGapSm,
            Text(
              action.label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(
          delay: (200 + index * 100).ms,
          duration: 400.ms,
          curve: Curves.easeOutCubic,
        ).slideY(
          begin: 0.2,
          delay: (200 + index * 100).ms,
          duration: 400.ms,
          curve: Curves.easeOutCubic,
        );
  }
}


