import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/constants/app_constants.dart';
import 'package:khetify/core/services/storage.dart';

// Theme Mode Provider
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(),
);

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(_getInitialTheme());

  static ThemeMode _getInitialTheme() {
    final themeIndex = Storage.get<int>(AppConstants.settingsBox, AppConstants.themeKey, defaultValue: 0);
    return ThemeMode.values[themeIndex ?? 0];
  }

  void setTheme(ThemeMode mode) {
    state = mode;
    Storage.set(AppConstants.settingsBox, AppConstants.themeKey, mode.index);
  }

  void toggleTheme() {
    setTheme(
      state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }
}

// Language Provider
final languageProvider = StateNotifierProvider<LanguageNotifier, Locale>(
  (ref) => LanguageNotifier(),
);

class LanguageNotifier extends StateNotifier<Locale> {
  LanguageNotifier() : super(_getInitialLanguage());

  static Locale _getInitialLanguage() {
    final langCode = Storage.get<String>(AppConstants.settingsBox, AppConstants.languageKey, defaultValue: 'en');
    return Locale(langCode ?? 'en');
  }

  void setLanguage(String langCode) {
    state = Locale(langCode);
    Storage.set(AppConstants.settingsBox, AppConstants.languageKey, langCode);
  }

  static const List<Map<String, String>> supportedLanguages = [
    {'code': 'en', 'name': 'English', 'native': 'English'},
    {'code': 'hi', 'name': 'Hindi', 'native': 'हिन्दी'},
    {'code': 'ta', 'name': 'Tamil', 'native': 'தமிழ்'},
    {'code': 'te', 'name': 'Telugu', 'native': 'తెలుగు'},
    {'code': 'kn', 'name': 'Kannada', 'native': 'ಕನ್ನಡ'},
    {'code': 'ml', 'name': 'Malayalam', 'native': 'മലയാളം'},
  ];
}

// Onboarding Provider
final onboardingProvider = StateNotifierProvider<OnboardingNotifier, bool>(
  (ref) => OnboardingNotifier(),
);

class OnboardingNotifier extends StateNotifier<bool> {
  OnboardingNotifier() : super(_hasCompletedOnboarding());

  static bool _hasCompletedOnboarding() {
    return Storage.get<bool>(AppConstants.settingsBox, AppConstants.onBoardingKey, defaultValue: false) ?? false;
  }

  void completeOnboarding() {
    state = true;
    Storage.set(AppConstants.settingsBox, AppConstants.onBoardingKey, true);
  }

  void resetOnboarding() {
    state = false;
    Storage.set(AppConstants.settingsBox, AppConstants.onBoardingKey, false);
  }
}

// Profile Provider
final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>(
  (ref) => ProfileNotifier(),
);

class ProfileState {
  final String name;
  final String? phone;
  final String? farmLocation;
  final bool notificationsEnabled;
  final bool offlineMode;

  const ProfileState({
    this.name = 'Farmer',
    this.phone,
    this.farmLocation,
    this.notificationsEnabled = true,
    this.offlineMode = false,
  });

  ProfileState copyWith({
    String? name,
    String? phone,
    String? farmLocation,
    bool? notificationsEnabled,
    bool? offlineMode,
  }) {
    return ProfileState(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      farmLocation: farmLocation ?? this.farmLocation,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      offlineMode: offlineMode ?? this.offlineMode,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier() : super(ProfileState()) {
    _loadProfile();
  }

  void _loadProfile() {
    state = ProfileState(
      name: Storage.get<String>(AppConstants.settingsBox, AppConstants.userNameKey, defaultValue: 'Farmer') ?? 'Farmer',
      phone: Storage.get<String>(AppConstants.settingsBox, 'user_phone'),
      farmLocation: Storage.get<String>(AppConstants.settingsBox, AppConstants.farmLocationKey),
      notificationsEnabled:
          Storage.get<bool>(AppConstants.settingsBox, AppConstants.notificationsEnabled, defaultValue: true) ?? true,
      offlineMode: Storage.get<bool>(AppConstants.settingsBox, AppConstants.offlineModeKey, defaultValue: false) ?? false,
    );
  }

  void updateName(String name) {
    state = state.copyWith(name: name);
    Storage.set(AppConstants.settingsBox, AppConstants.userNameKey, name);
  }

  void updatePhone(String phone) {
    state = state.copyWith(phone: phone);
    Storage.set(AppConstants.settingsBox, 'user_phone', phone);
  }

  void updateFarmLocation(String location) {
    state = state.copyWith(farmLocation: location);
    Storage.set(AppConstants.settingsBox, AppConstants.farmLocationKey, location);
  }

  void toggleNotifications() {
    final newValue = !state.notificationsEnabled;
    state = state.copyWith(notificationsEnabled: newValue);
    Storage.set(AppConstants.settingsBox, AppConstants.notificationsEnabled, newValue);
  }

  void toggleOfflineMode() {
    final newValue = !state.offlineMode;
    state = state.copyWith(offlineMode: newValue);
    Storage.set(AppConstants.settingsBox, AppConstants.offlineModeKey, newValue);
  }
}
