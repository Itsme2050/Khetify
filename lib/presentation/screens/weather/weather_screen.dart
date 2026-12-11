import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/theme/app_colors.dart';
import 'package:khetify/core/theme/app_spacing.dart';
import 'package:khetify/core/theme/app_typography.dart';
import 'package:khetify/core/widgets/app_card.dart';
import 'package:khetify/domain/models/weather_model.dart';
import 'package:khetify/presentation/providers/weather_provider.dart';
import 'package:khetify/core/widgets/connectivity_indicator.dart';
import 'package:khetify/presentation/providers/connectivity_provider.dart';

class WeatherScreen extends ConsumerStatefulWidget {
  const WeatherScreen({super.key});

  @override
  ConsumerState<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends ConsumerState<WeatherScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _weatherAnimController;

  @override
  void initState() {
    super.initState();
    _weatherAnimController = AnimationController(
      vsync: this,
      duration: 4.s,
    )..repeat();
  }

  @override
  void dispose() {
    _weatherAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weatherAsync = ref.watch(weatherProvider);

    return Scaffold(
      body: SafeArea(
        child: weatherAsync.when(
          data: (weather) => _buildWeatherContent(theme, weather),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => _buildWeatherContent(theme, WeatherModel.sample),
        ),
      ),
    );
  }

  Widget _buildWeatherContent(ThemeData theme, WeatherModel weather) {
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _getWeatherGradient(weather.condition, isDark),
          stops: const [0.0, 0.4, 1.0],
        ),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                  splashRadius: 20,
                ),
                const ConnectivityIndicator(),
                AppSpacing.hGapSm,
                IconButton(
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                  onPressed: () => ref.read(weatherProvider.notifier).refreshWeather(),
                  splashRadius: 20,
                ),
              ],
            ),
          ),

          // Current Weather
          _buildCurrentWeather(theme, weather),

          // Hourly Forecast
          _buildHourlyForecast(theme, weather),

          AppSpacing.vGapMd,

          // Details + 7-day
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Weather details grid
                    _buildDetailsGrid(theme, weather),
                    AppSpacing.vGapLg,

                    // 7-day forecast
                    Text(
                      '7-Day Forecast',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    AppSpacing.vGapMd,

                    ...weather.forecast.asMap().entries.map((entry) {
                      return _buildForecastItem(theme, entry.value, entry.key);
                    }),

                    AppSpacing.vGapLg,

                    // Farm advisory
                    _buildFarmAdvisory(theme, weather),
                    AppSpacing.vGapXxl,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentWeather(ThemeData theme, WeatherModel weather) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Animated weather icon
          AnimatedBuilder(
            animation: _weatherAnimController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, sin(_weatherAnimController.value * 2 * pi) * 5),
                child: Icon(
                  _getWeatherIcon(weather.condition),
                  size: 72,
                  color: Colors.white,
                ),
              );
            },
          ),
          AppSpacing.vGapSm,

          // Temperature
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                weather.temperature.round().toString(),
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w200,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              Text(
                '°C',
                style: AppTypography.headlineLarge.copyWith(
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ),
          AppSpacing.vGapSm,

          Text(
            weather.description,
            style: AppTypography.titleLarge.copyWith(
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          AppSpacing.vGapXs,
          Text(
            'H: ${weather.tempMax.round()}° L: ${weather.tempMin.round()}°',
            style: AppTypography.bodyLarge.copyWith(
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          AppSpacing.vGapSm,
          Text(
            weather.location,
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms);
  }

  Widget _buildHourlyForecast(ThemeData theme, WeatherModel weather) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: weather.hourlyForecast.length,
        itemBuilder: (context, index) {
          final hour = weather.hourlyForecast[index];
          return Container(
            width: 64,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  '${hour.time.hour}:00',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                const Spacer(),
                Icon(
                  _getWeatherIcon(hour.condition),
                  color: Colors.white,
                  size: 20,
                ),
                const Spacer(),
                Text(
                  '${hour.temperature.round()}°',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ],
            ),
          ).animate().fadeIn(
                delay: (index * 80).ms,
                duration: 300.ms,
              ).slideY(begin: 0.3, curve: Curves.easeOutCubic);
        },
      ),
    );
  }

  Widget _buildDetailsGrid(ThemeData theme, WeatherModel weather) {
    final details = [
      {'icon': Icons.water_drop_rounded, 'label': 'Humidity', 'value': '${weather.humidity}%'},
      {'icon': Icons.air_rounded, 'label': 'Wind Speed', 'value': '${weather.windSpeed.round()} km/h'},
      {'icon': Icons.visibility_rounded, 'label': 'Visibility', 'value': '${weather.visibility} km'},
      {'icon': Icons.speed_rounded, 'label': 'Pressure', 'value': '${weather.pressure} hPa'},
      {'icon': Icons.wb_sunny_rounded, 'label': 'UV Index', 'value': '${weather.uvIndex}'},
      {'icon': Icons.thermostat_rounded, 'label': 'Feels Like', 'value': '${weather.feelsLike.round()}°'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: details.length,
      itemBuilder: (context, index) {
        final detail = details[index];
        return AppCard(
          padding: const EdgeInsets.all(12),
          animate: true,
          animationDelay: index * 100,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(detail['icon'] as IconData, size: 20, color: AppColors.primary),
              AppSpacing.vGapSm,
              Text(
                detail['value'] as String,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                detail['label'] as String,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildForecastItem(ThemeData theme, DailyForecast forecast, int index) {
    final dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final dayName = index == 0 ? 'Today' : dayNames[forecast.date.weekday % 7];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              dayName,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: index == 0 ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          Icon(
            _getWeatherIcon(forecast.condition),
            size: 20,
            color: AppColors.accent,
          ),
          AppSpacing.hGapSm,
          Expanded(
            child: Text(
              forecast.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            '${forecast.tempMin.round()}°',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          AppSpacing.hGapSm,
          // Temperature bar
          Container(
            width: 60,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (forecast.tempMax - forecast.tempMin) / 20,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.tertiary,
                      AppColors.accent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          AppSpacing.hGapSm,
          SizedBox(
            width: 32,
            child: Text(
              '${forecast.tempMax.round()}°',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(
          delay: (200 + index * 80).ms,
          duration: 300.ms,
        ).slideX(begin: 0.1, curve: Curves.easeOutCubic);
  }

  Widget _buildFarmAdvisory(ThemeData theme, WeatherModel weather) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      animate: true,
      animationDelay: 600,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.eco_rounded, size: 20, color: AppColors.primary),
              AppSpacing.hGapSm,
              Text(
                'Farm Advisory',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          AppSpacing.vGapSm,
          Text(
            weather.condition == WeatherCondition.rainy
                ? '⚠️ Heavy rain expected. Delay pesticide spraying and ensure proper drainage in fields.'
                : weather.temperature > 35
                    ? '☀️ High temperature alert! Irrigate crops in the evening. Protect seedlings with shade nets.'
                    : '✅ Weather conditions are favorable for farming activities. Good time for sowing and transplanting.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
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

  List<Color> _getWeatherGradient(WeatherCondition condition, bool isDark) {
    if (isDark) {
      return [const Color(0xFF1A1A2E), const Color(0xFF16213E), const Color(0xFF0F3460)];
    }
    switch (condition) {
      case WeatherCondition.sunny:
        return [const Color(0xFF87CEEB), const Color(0xFFFF9800), const Color(0xFFFFF8E1)];
      case WeatherCondition.cloudy:
      case WeatherCondition.partlyCloudy:
        return [const Color(0xFF90A4AE), const Color(0xFFB0BEC5), const Color(0xFFCFD8DC)];
      case WeatherCondition.rainy:
        return [const Color(0xFF37474F), const Color(0xFF546E7A), const Color(0xFF78909C)];
      case WeatherCondition.stormy:
        return [const Color(0xFF1A237E), const Color(0xFF283593), const Color(0xFF3949AB)];
      case WeatherCondition.snowy:
        return [const Color(0xFFE3F2FD), const Color(0xFFBBDEFB), const Color(0xFF90CAF9)];
      case WeatherCondition.foggy:
        return [const Color(0xFFBDBDBD), const Color(0xFFD6D6D6), const Color(0xFFEEEEEE)];
      case WeatherCondition.windy:
        return [const Color(0xFF81D4FA), const Color(0xFF4FC3F7), const Color(0xFF29B6F6)];
      case WeatherCondition.night:
        return [const Color(0xFF0D1B2A), const Color(0xFF1B2838), const Color(0xFF2C3E50)];
    }
  }
}
