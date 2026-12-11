enum WeatherCondition {
  sunny,
  cloudy,
  partlyCloudy,
  rainy,
  stormy,
  snowy,
  foggy,
  windy,
  night,
}

class WeatherModel {
  final String location;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final double windSpeed;
  final int visibility;
  final double pressure;
  final int uvIndex;
  final String description;
  final WeatherCondition condition;
  final DateTime timestamp;
  final List<DailyForecast> forecast;
  final List<HourlyForecast> hourlyForecast;

  const WeatherModel({
    required this.location,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.windSpeed,
    required this.visibility,
    required this.pressure,
    required this.uvIndex,
    required this.description,
    required this.condition,
    required this.timestamp,
    this.forecast = const [],
    this.hourlyForecast = const [],
  });

  static const sample = WeatherModel(
    location: 'Lucknow, Uttar Pradesh',
    temperature: 32.5,
    feelsLike: 35.0,
    tempMin: 28.0,
    tempMax: 36.0,
    humidity: 65,
    windSpeed: 12.5,
    visibility: 8,
    pressure: 1013,
    uvIndex: 7,
    description: 'Partly Cloudy',
    condition: WeatherCondition.partlyCloudy,
    timestamp: DateTime(2026, 7, 21, 10, 30),
    forecast: DailyForecast.samples,
    hourlyForecast: HourlyForecast.samples,
  );
}

class DailyForecast {
  final DateTime date;
  final double tempMin;
  final double tempMax;
  final WeatherCondition condition;
  final double precipitation;
  final String description;

  const DailyForecast({
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.condition,
    required this.precipitation,
    required this.description,
  });

  static const samples = [
    DailyForecast(
      date: DateTime(2026, 7, 22),
      tempMin: 27.0,
      tempMax: 35.0,
      condition: WeatherCondition.sunny,
      precipitation: 0,
      description: 'Sunny',
    ),
    DailyForecast(
      date: DateTime(2026, 7, 23),
      tempMin: 26.0,
      tempMax: 34.0,
      condition: WeatherCondition.partlyCloudy,
      precipitation: 10,
      description: 'Partly Cloudy',
    ),
    DailyForecast(
      date: DateTime(2026, 7, 24),
      tempMin: 25.0,
      tempMax: 32.0,
      condition: WeatherCondition.rainy,
      precipitation: 65,
      description: 'Light Rain',
    ),
    DailyForecast(
      date: DateTime(2026, 7, 25),
      tempMin: 24.0,
      tempMax: 30.0,
      condition: WeatherCondition.rainy,
      precipitation: 80,
      description: 'Moderate Rain',
    ),
    DailyForecast(
      date: DateTime(2026, 7, 26),
      tempMin: 25.0,
      tempMax: 31.0,
      condition: WeatherCondition.cloudy,
      precipitation: 20,
      description: 'Cloudy',
    ),
    DailyForecast(
      date: DateTime(2026, 7, 27),
      tempMin: 26.0,
      tempMax: 33.0,
      condition: WeatherCondition.sunny,
      precipitation: 0,
      description: 'Sunny',
    ),
    DailyForecast(
      date: DateTime(2026, 7, 28),
      tempMin: 27.0,
      tempMax: 36.0,
      condition: WeatherCondition.sunny,
      precipitation: 0,
      description: 'Sunny',
    ),
  ];
}

class HourlyForecast {
  final DateTime time;
  final double temperature;
  final WeatherCondition condition;

  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.condition,
  });

  static const samples = [
    HourlyForecast(
      time: DateTime(2026, 7, 21, 6, 0),
      temperature: 28.0,
      condition: WeatherCondition.sunny,
    ),
    HourlyForecast(
      time: DateTime(2026, 7, 21, 9, 0),
      temperature: 31.0,
      condition: WeatherCondition.partlyCloudy,
    ),
    HourlyForecast(
      time: DateTime(2026, 7, 21, 12, 0),
      temperature: 35.0,
      condition: WeatherCondition.partlyCloudy,
    ),
    HourlyForecast(
      time: DateTime(2026, 7, 21, 15, 0),
      temperature: 33.0,
      condition: WeatherCondition.cloudy,
    ),
    HourlyForecast(
      time: DateTime(2026, 7, 21, 18, 0),
      temperature: 30.0,
      condition: WeatherCondition.cloudy,
    ),
    HourlyForecast(
      time: DateTime(2026, 7, 21, 21, 0),
      temperature: 28.0,
      condition: WeatherCondition.night,
    ),
  ];
}
