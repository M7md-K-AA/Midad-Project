import 'package:shared_preferences/shared_preferences.dart';
import 'package:midad_project/core/constants/app_keys.dart';

/// Handles non-sensitive local persistence using SharedPreferences.
class CacheService {
  final SharedPreferences _prefs;

  CacheService(this._prefs);

  // Theme
  bool get isDarkTheme => _prefs.getBool(AppKeys.isDarkThemeKey) ?? false;
  Future<bool> setDarkTheme(bool value) =>
      _prefs.setBool(AppKeys.isDarkThemeKey, value);

  // Onboarding
  bool get hasSeenOnboarding =>
      _prefs.getBool(AppKeys.hasSeenOnboardingKey) ?? false;
  Future<bool> setHasSeenOnboarding(bool value) =>
      _prefs.setBool(AppKeys.hasSeenOnboardingKey, value);

  // Recent Searches
  List<String> get recentSearches =>
      _prefs.getStringList(AppKeys.recentSearchesKey) ?? [];
  Future<bool> setRecentSearches(List<String> queries) =>
      _prefs.setStringList(AppKeys.recentSearchesKey, queries);
  Future<bool> clearRecentSearches() =>
      _prefs.remove(AppKeys.recentSearchesKey);

  // Generic helpers
  Future<bool> clearAll() => _prefs.clear();
}
