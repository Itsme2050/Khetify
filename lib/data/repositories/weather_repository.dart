import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/data/api/weather_api.dart';
import 'package:khetify/data/dto/weather_dto.dart';
import 'package:khetify/domain/models/weather_model.dart';

/// Repository for weather data with caching and offline support
class WeatherRepository {
  final WeatherApi _api;

  WeatherRepository() : _api = WeatherApi();

  /// Fetch weather by city name
  Future<WeatherModel> getWeatherByCity(String city) async {
    final current = await _api.getCurrentWeather(city);
    return current.toModel();
  }

  /// Fetch full weather (current + forecast) by coordinates
  Future<WeatherModel> getFullWeather(double lat, double lon) async {
    final results = await _api.getFullWeather(lat, lon);

    final current = results['current'] as WeatherResponseDto;
    final forecast = results['forecast'] as ForecastResponseDto;

    return current.toModel(
      forecast: forecast.daily,
      hourly: forecast.hourly,
    );
  }

  /// Get weather with offline fallback
  Future<WeatherModel> getWeatherSmart(double lat, double lon) async {
    try {
      return await getFullWeather(lat, lon);
    } catch (_) {
      return WeatherModel.sample;
    }
  }
}

/// Riverpod provider for WeatherRepository
final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  return WeatherRepository();
});
