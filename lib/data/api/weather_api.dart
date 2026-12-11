import 'package:khetify/core/constants/app_constants.dart';
import 'package:khetify/data/api/api_client.dart';
import 'package:khetify/data/dto/weather_dto.dart';

class WeatherApi {
  final ApiClient _client;

  WeatherApi()
      : _client = ApiClient(
          baseUrl: AppConstants.weatherBaseUrl,
          apiKey: AppConstants.weatherApiKey,
        );

  /// Fetch current weather by city name
  Future<WeatherResponseDto> getCurrentWeather(String city) async {
    final response = await _client.get(
      '/weather',
      queryParameters: {
        'q': city,
        'units': 'metric',
      },
      cacheKey: 'weather_$city',
    );

    return WeatherResponseDto.fromJson(response.data as Map<String, dynamic>);
  }

  /// Fetch current weather by coordinates
  Future<WeatherResponseDto> getWeatherByCoords(
      double lat, double lon) async {
    final response = await _client.get(
      '/weather',
      queryParameters: {
        'lat': lat,
        'lon': lon,
        'units': 'metric',
      },
      cacheKey: 'weather_${lat}_$lon',
    );

    return WeatherResponseDto.fromJson(response.data as Map<String, dynamic>);
  }

  /// Fetch 5-day/3-hour forecast
  Future<ForecastResponseDto> getForecast(double lat, double lon) async {
    final response = await _client.get(
      '/forecast',
      queryParameters: {
        'lat': lat,
        'lon': lon,
        'units': 'metric',
        'cnt': 40, // 5 days * 8 readings per day
      },
      cacheKey: 'forecast_${lat}_$lon',
    );

    final json = response.data as Map<String, dynamic>;
    final timezone = (json['city']?['timezone'] as num?)?.toInt() ?? 0;
    return ForecastResponseDto.fromJson(json, timezone);
  }

  /// Fetch both current weather and forecast in one call
  Future<Map<String, dynamic>> getFullWeather(double lat, double lon) async {
    final results = await Future.wait([
      getWeatherByCoords(lat, lon),
      getForecast(lat, lon),
    ]);

    return {
      'current': results[0] as WeatherResponseDto,
      'forecast': results[1] as ForecastResponseDto,
    };
  }
}
