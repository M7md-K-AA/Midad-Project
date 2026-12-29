import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:midad_project/core/constants/app_keys.dart';

/// Handles sensitive local persistence (tokens, credentials) using FlutterSecureStorage.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService(this._storage);

  Future<String?> getAccessToken() =>
      _storage.read(key: AppKeys.accessTokenKey);

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: AppKeys.accessTokenKey, value: token);

  Future<String?> getRefreshToken() =>
      _storage.read(key: AppKeys.refreshTokenKey);

  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: AppKeys.refreshTokenKey, value: token);

  Future<String?> getUserId() => _storage.read(key: AppKeys.userIdKey);

  Future<void> saveUserId(String userId) =>
      _storage.write(key: AppKeys.userIdKey, value: userId);

  Future<bool> hasValidSession() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearSession() async {
    await _storage.delete(key: AppKeys.accessTokenKey);
    await _storage.delete(key: AppKeys.refreshTokenKey);
    await _storage.delete(key: AppKeys.userIdKey);
  }
}
