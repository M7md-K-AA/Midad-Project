class AppKeys {
  AppKeys._();

  // SharedPreferences (Non-Sensitive)
  static const String isDarkThemeKey = 'is_dark_theme';
  static const String hasSeenOnboardingKey = 'has_seen_onboarding';
  static const String recentSearchesKey = 'recent_searches';
  static const String localeKey = 'locale';

  // FlutterSecureStorage (Sensitive)
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';

  // API response cache (Non-Sensitive)
  static const String categoriesCacheKey = 'cache_categories';
  static const String booksCacheKey = 'cache_books';
  static const String favoritesCacheKey = 'cache_favorites';
  static const String ordersCacheKey = 'cache_orders';
  static const String notificationsCacheKey = 'cache_notifications';
  static const String cachedUserKey = 'cached_user';
}
