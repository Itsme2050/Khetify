class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Khetify';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Smart Farming, Smarter Growth';

  // Hive Box Names
  static const String settingsBox = 'settings';
  static const String calendarBox = 'calendar';
  static const String chatBox = 'chat';
  static const String scansBox = 'scans';
  static const String cropsBox = 'crops';

  // API Keys (replace with your own)
  static const String weatherApiKey = 'YOUR_OPENWEATHER_API_KEY';
  static const String geminiApiKey = 'YOUR_GEMINI_API_KEY';

  // API URLs
  static const String weatherBaseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String cropApiUrl = 'https://api.data.gov.in/resource';

  // Storage Keys
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';
  static const String onBoardingKey = 'onboarding_complete';
  static const String userNameKey = 'user_name';
  static const String farmLocationKey = 'farm_location';
  static const String notificationsEnabled = 'notifications_enabled';
  static const String offlineModeKey = 'offline_mode';

  // Animation Durations
  static const Duration fastAnim = Duration(milliseconds: 200);
  static const Duration normalAnim = Duration(milliseconds: 350);
  static const Duration slowAnim = Duration(milliseconds: 600);
  static const Duration pageTransition = Duration(milliseconds: 400);

  // Dimensions
  static const double cardBorderRadius = 16.0;
  static const double buttonBorderRadius = 14.0;
  static const double inputBorderRadius = 12.0;
  static const double standardPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double cardElevation = 2.0;

  // Feature Flags
  static const bool enableVoiceInput = true;
  static const bool enableOfflineSync = true;
  static const int maxOfflineScans = 50;
  static const int cacheExpiryDays = 7;
}
