class AppKeys {
  AppKeys._();

  // SharedPreferences (Non-Sensitive)
  static const String isDarkThemeKey = 'is_dark_theme';
  static const String hasSeenOnboardingKey = 'has_seen_onboarding';
  static const String recentSearchesKey = 'recent_searches';

  // FlutterSecureStorage (Sensitive)
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
}
