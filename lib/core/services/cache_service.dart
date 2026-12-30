import 'dart:convert';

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

  // Locale
  String get locale => _prefs.getString(AppKeys.localeKey) ?? 'ar';
  Future<bool> setLocale(String locale) =>
      _prefs.setString(AppKeys.localeKey, locale);

  // API response cache
  List<dynamic>? getJsonList(String key) {
    final encoded = _prefs.getString(key);
    if (encoded == null || encoded.isEmpty) return null;
    try {
      final decoded = jsonDecode(encoded);
      return decoded is List ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> setJsonList(String key, List<dynamic> value) =>
      _prefs.setString(key, jsonEncode(value));

  Map<String, dynamic>? getJsonMap(String key) {
    final encoded = _prefs.getString(key);
    if (encoded == null || encoded.isEmpty) return null;
    try {
      final decoded = jsonDecode(encoded);
      return decoded is Map<String, dynamic>
          ? decoded
          : decoded is Map
          ? decoded.map((key, value) => MapEntry(key.toString(), value))
          : null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> setJsonMap(String key, Map<String, dynamic> value) =>
      _prefs.setString(key, jsonEncode(value));

  String? get cachedUserJson => _prefs.getString(AppKeys.cachedUserKey);
  Future<bool> saveCachedUserJson(String json) =>
      _prefs.setString(AppKeys.cachedUserKey, json);
  Future<bool> clearCachedUser() => remove(AppKeys.cachedUserKey);

  Future<bool> remove(String key) => _prefs.remove(key);

  // Generic helpers
  Future<bool> clearAll() => _prefs.clear();
}
