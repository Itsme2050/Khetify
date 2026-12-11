import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:khetify/data/api/api_client.dart';
import 'package:khetify/data/repositories/weather_repository.dart';
import 'package:khetify/domain/models/weather_model.dart';
import 'package:khetify/presentation/providers/connectivity_provider.dart';
import 'package:khetify/core/services/connectivity_service.dart';

class WeatherNotifier extends StateNotifier<AsyncValue<WeatherModel>> {
  final WeatherRepository _repository;
  final ApiClient _client;
  final Ref _ref;

  WeatherNotifier(this._ref)
      : _repository = WeatherRepository(),
        _client = ApiClient(baseUrl: ''),
        super(const AsyncValue.loading()) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final hasPermission = await _requestLocationPermission();
      if (hasPermission) {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 10),
          ),
        );
        await fetchWeatherByLocation(position.latitude, position.longitude);
      } else {
        // Fall back to default location
        await _loadSampleData();
      }
    } catch (e) {
      // If location fails, use sample data
      await _loadSampleData();
    }
  }

  Future<bool> _requestLocationPermission() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      final result = await Geolocator.requestPermission();
      return result == LocationPermission.always ||
          result == LocationPermission.whileInUse;
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<void> _loadSampleData() async {
    state = AsyncValue.data(WeatherModel.sample);
  }

  /// Refresh current weather data
  Future<void> refreshWeather() async {
    try {
      state = const AsyncValue.loading();
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );
      final weather = await _repository.getWeatherSmart(
        position.latitude,
        position.longitude,
      );
      state = AsyncValue.data(weather);
    } catch (e) {
      // If refresh fails, try to keep existing data or use sample
      if (state.value == null) {
        state = AsyncValue.data(WeatherModel.sample);
      } else {
        // Keep current data, show error toast in UI layer
      }
    }
  }

  /// Fetch weather by coordinates with smart offline handling
  Future<void> fetchWeatherByLocation(double lat, double lng) async {
    try {
      state = const AsyncValue.loading();

      // Use connectivity state to decide fetch strategy
      final isOffline = _ref.read(isOfflineProvider);
      final weather = isOffline
          ? WeatherModel.sample
          : await _repository.getFullWeather(lat, lng);

      state = AsyncValue.data(weather);
    } on ApiException catch (e) {
      state = AsyncValue.data(WeatherModel.sample);
    } catch (e) {
      state = AsyncValue.data(WeatherModel.sample);
    }
  }

  /// Fetch weather for a specific city
  Future<void> fetchWeatherByCity(String city) async {
    try {
      state = const AsyncValue.loading();
      final weather = await _repository.getWeatherByCity(city);
      state = AsyncValue.data(weather);
    } catch (e) {
      state = AsyncValue.data(WeatherModel.sample);
    }
  }
}

final weatherProvider =
    StateNotifierProvider<WeatherNotifier, AsyncValue<WeatherModel>>(
  (ref) => WeatherNotifier(ref),
);
