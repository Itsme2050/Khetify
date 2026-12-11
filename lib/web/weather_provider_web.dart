import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/data/api/api_client.dart';
import 'package:khetify/data/repositories/weather_repository.dart';
import 'package:khetify/domain/models/weather_model.dart';
import 'package:khetify/presentation/providers/connectivity_provider.dart';

/// Web-tailored [WeatherNotifier] that skips [Geolocator] (not available on
/// web) and uses a default location (Delhi) instead.
class WeatherNotifierWeb extends StateNotifier<AsyncValue<WeatherModel>> {
  final WeatherRepository _repository;
  final Ref _ref;

  WeatherNotifierWeb(this._ref)
      : _repository = WeatherRepository(),
        super(const AsyncValue.loading()) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      // Use a default location (Delhi) since geolocator is unavailable on web.
      await fetchWeatherByLocation(28.6139, 77.2090);
    } catch (e) {
      state = AsyncValue.data(WeatherModel.sample);
    }
  }

  Future<void> refreshWeather() async {
    try {
      state = const AsyncValue.loading();
      await fetchWeatherByLocation(28.6139, 77.2090);
    } catch (e) {
      if (state.value == null) {
        state = AsyncValue.data(WeatherModel.sample);
      }
    }
  }

  Future<void> fetchWeatherByLocation(double lat, double lng) async {
    try {
      state = const AsyncValue.loading();
      final isOffline = _ref.read(isOfflineProvider);
      final weather = isOffline
          ? WeatherModel.sample
          : await _repository.getFullWeather(lat, lng);
      state = AsyncValue.data(weather);
    } on ApiException {
      state = AsyncValue.data(WeatherModel.sample);
    } catch (e) {
      state = AsyncValue.data(WeatherModel.sample);
    }
  }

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

final weatherProviderWeb = StateNotifierProvider<WeatherNotifierWeb, AsyncValue<WeatherModel>>(
  (ref) => WeatherNotifierWeb(ref),
);
