import 'package:khetify/domain/models/weather_model.dart';

/// OpenWeatherMap Current Weather API Response DTO
class WeatherResponseDto {
  final double lat;
  final double lon;
  final String location;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final double windSpeed;
  final int visibility;
  final double pressure;
  final int clouds;
  final String description;
  final String mainCondition;
  final int dt;
  final int timezone;

  WeatherResponseDto({
    required this.lat,
    required this.lon,
    required this.location,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.windSpeed,
    required this.visibility,
    required this.pressure,
    required this.clouds,
    required this.description,
    required this.mainCondition,
    required this.dt,
    required this.timezone,
  });

  factory WeatherResponseDto.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>? ?? {};
    final weather = (json['weather'] as List<dynamic>?)?.first as Map<String, dynamic>? ?? {};
    final wind = json['wind'] as Map<String, dynamic>? ?? {};
    final sys = json['sys'] as Map<String, dynamic>? ?? {};

    return WeatherResponseDto(
      lat: (json['coord']?['lat'] as num?)?.toDouble() ?? 0,
      lon: (json['coord']?['lon'] as num?)?.toDouble() ?? 0,
      location: '${json['name'] ?? ''}, ${sys['country'] ?? ''}',
      temperature: _toCelsius(main['temp']),
      feelsLike: _toCelsius(main['feels_like']),
      tempMin: _toCelsius(main['temp_min']),
      tempMax: _toCelsius(main['temp_max']),
      humidity: main['humidity'] ?? 0,
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0,
      visibility: (json['visibility'] as num?)?.toInt() ?? 10,
      pressure: (main['pressure'] as num?)?.toDouble() ?? 1013,
      clouds: json['clouds']?['all'] ?? 0,
      description: (weather['description'] as String?) ?? '',
      mainCondition: (weather['main'] as String?) ?? 'Clear',
      dt: json['dt'] ?? 0,
      timezone: json['timezone'] ?? 0,
    );
  }

  WeatherModel toModel({
    List<DailyForecast> forecast = const [],
    List<HourlyForecast> hourly = const [],
  }) {
    return WeatherModel(
      location: location,
      temperature: temperature,
      feelsLike: feelsLike,
      tempMin: tempMin,
      tempMax: tempMax,
      humidity: humidity,
      windSpeed: windSpeed,
      visibility: visibility ~/ 1000,
      pressure: pressure,
      uvIndex: 0, // UV requires separate API call
      description: description,
      condition: _mapCondition(mainCondition, clouds),
      timestamp: DateTime.fromMillisecondsSinceEpoch(dt * 1000),
      forecast: forecast,
      hourlyForecast: hourly,
    );
  }

  static double _toCelsius(dynamic kelvin) {
    if (kelvin == null) return 0;
    // OpenWeather returns Kelvin by default, convert to Celsius
    return ((kelvin as num).toDouble() - 273.15).roundToDouble();
  }

  static WeatherCondition _mapCondition(String main, int clouds) {
    switch (main.toLowerCase()) {
      case 'clear':
        return WeatherCondition.sunny;
      case 'clouds':
        return clouds > 50 ? WeatherCondition.cloudy : WeatherCondition.partlyCloudy;
      case 'rain':
      case 'drizzle':
        return WeatherCondition.rainy;
      case 'thunderstorm':
        return WeatherCondition.stormy;
      case 'snow':
        return WeatherCondition.snowy;
      case 'fog':
      case 'mist':
      case 'haze':
        return WeatherCondition.foggy;
      case 'dust':
      case 'sand':
      case 'squall':
      case 'tornado':
        return WeatherCondition.windy;
      default:
        return WeatherCondition.partlyCloudy;
    }
  }
}

/// OpenWeatherMap 5-day/3-hour Forecast DTO
class ForecastResponseDto {
  final List<DailyForecast> daily;
  final List<HourlyForecast> hourly;

  ForecastResponseDto({required this.daily, required this.hourly});

  factory ForecastResponseDto.fromJson(Map<String, dynamic> json, int timezone) {
    final list = (json['list'] as List<dynamic>?) ?? [];
    final now = DateTime.now();

    // Group by day for daily forecast
    final Map<String, List<Map<String, dynamic>>> dayGroups = {};
    final List<HourlyForecast> hourlyList = [];

    for (final item in list) {
      final itemMap = item as Map<String, dynamic>;
      final dt = itemMap['dt'] as int;
      final date = DateTime.fromMillisecondsSinceEpoch(dt * 1000);
      final hourKey = '${date.year}-${date.month}-${date.day}';

      dayGroups.putIfAbsent(hourKey, () => []);
      dayGroups[hourKey]!.add(itemMap);

      // Add to hourly (every 3 hours)
      hourlyList.add(HourlyForecast(
        time: date,
        temperature: _toCelsius(itemMap['main']?['temp']),
        condition: _mapCondition(
          (itemMap['weather']?[0]?['main'] as String?) ?? '',
          itemMap['clouds']?['all'] ?? 0,
        ),
      ));
    }

    // Build daily forecast (first 7 days)
    final dailyList = dayGroups.entries.take(7).map((entry) {
      final items = entry.value;
      final temps = items.map((i) => i['main']?['temp'] as num).toList();
      final weatherMain = items.first['weather']?[0]?['main'] as String? ?? '';
      final weatherDesc = items.first['weather']?[0]?['description'] as String? ?? '';
      final clouds = items.first['clouds']?['all'] ?? 0;
      final dateParts = entry.key.split('-').map(int.parse).toList();

      return DailyForecast(
        date: DateTime(dateParts[0], dateParts[1], dateParts[2]),
        tempMin: _toCelsius(temps.reduce((a, b) => a < b ? a : b)),
        tempMax: _toCelsius(temps.reduce((a, b) => a > b ? a : b)),
        condition: _mapCondition(weatherMain, clouds),
        precipitation: (items.fold<double>(
              0,
              (sum, i) => sum + ((i['pop'] as num?)?.toDouble() ?? 0),
            ) /
            items.length) *
            100,
        description: weatherDesc,
      );
    }).toList();

    return ForecastResponseDto(
      daily: dailyList,
      hourly: hourlyList.take(24).toList(),
    );
  }

  static double _toCelsius(dynamic kelvin) {
    if (kelvin == null) return 0;
    return ((kelvin as num).toDouble() - 273.15).roundToDouble();
  }

  static WeatherCondition _mapCondition(String main, int clouds) {
    switch (main.toLowerCase()) {
      case 'clear':
        return WeatherCondition.sunny;
      case 'clouds':
        return clouds > 50 ? WeatherCondition.cloudy : WeatherCondition.partlyCloudy;
      case 'rain':
      case 'drizzle':
        return WeatherCondition.rainy;
      case 'thunderstorm':
        return WeatherCondition.stormy;
      case 'snow':
        return WeatherCondition.snowy;
      case 'fog':
      case 'mist':
      case 'haze':
        return WeatherCondition.foggy;
      default:
        return clouds > 50 ? WeatherCondition.cloudy : WeatherCondition.partlyCloudy;
    }
  }
}
