import 'dart:convert';

import 'package:midad_project/core/errors/api_exception.dart';
import 'package:midad_project/core/network/dio_client.dart';
import 'package:midad_project/core/resources/app_url.dart';
import 'package:midad_project/core/services/cache_service.dart';
import 'package:midad_project/core/services/secure_storage_service.dart';
import 'package:midad_project/models/models.dart';

class AuthService {
  final DioClient _client;
  final SecureStorageService _secureStorage;
  final CacheService _cache;

  AuthService(this._client, this._secureStorage, this._cache);

  Future<ApiResponse<AuthResponseModel>> register(
    RegisterRequestModel request,
  ) async {
    try {
      final response = await _client.post<dynamic>(
        AppUrl.register,
        data: request.toJson(),
      );
      final json = _responseMap(response.data);
      final auth = ApiResponse<AuthResponseModel>.fromJson(
        json,
        (data) => AuthResponseModel.fromJson(_mapData(data)),
      );
      return auth;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<ApiResponse<AuthResponseModel>> login(
    LoginRequestModel request,
  ) async {
    try {
      final response = await _client.post<dynamic>(
        AppUrl.login,
        data: request.toJson(),
      );
      final auth = ApiResponse<AuthResponseModel>.fromJson(
        _responseMap(response.data),
        (data) => AuthResponseModel.fromJson(_mapData(data)),
      );
      await _saveSession(auth.data);
      if (auth.data != null) {
        await _cache.saveCachedUserJson(jsonEncode(auth.data!.user.toJson()));
      }
      return auth;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<String> logout() async {
    try {
      final response = await _client.post<dynamic>(AppUrl.logout);
      final json = _responseMap(response.data);
      return JsonParsers.asString(json['message']);
    } catch (_) {
      rethrow;
    } finally {
      try {
        await _secureStorage.clearSession();
      } finally {
        await _cache.clearCachedUser();
      }
    }
  }

  Future<String> changePassword(ChangePasswordRequestModel request) async {
    try {
      final response = await _client.patch<dynamic>(
        AppUrl.changePassword,
        data: request.toJson(),
      );
      final json = _responseMap(response.data);
      final message = JsonParsers.asString(json['message'], fallback: '');
      await _secureStorage.clearSession();
      await _cache.clearCachedUser();
      return message.isEmpty ? 'OK' : message;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<String> forgotPassword(ForgotPasswordRequestModel request) async {
    try {
      final response = await _client.post<dynamic>(
        AppUrl.forgotPassword,
        data: request.toJson(),
      );
      final json = _responseMap(response.data);
      final message = JsonParsers.asString(json['message'], fallback: '');
      return message.isEmpty ? 'OK' : message;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<ApiResponse<VerifyResetCodeResponseModel>> verifyCode(
    VerifyResetCodeRequestModel request,
  ) async {
    try {
      final response = await _client.post<dynamic>(
        AppUrl.verifyCode,
        data: request.toJson(),
      );
      return ApiResponse<VerifyResetCodeResponseModel>.fromJson(
        _responseMap(response.data),
        (data) => VerifyResetCodeResponseModel.fromJson(_mapData(data)),
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<String> resetPassword(ResetPasswordRequestModel request) async {
    try {
      final response = await _client.post<dynamic>(
        AppUrl.resetPassword,
        data: request.toJson(),
      );
      final json = _responseMap(response.data);
      final message = JsonParsers.asString(json['message'], fallback: '');
      return message.isEmpty ? 'OK' : message;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<void> _saveSession(AuthResponseModel? auth) async {
    if (auth == null) return;
    if (auth.token != null && auth.token!.isNotEmpty) {
      await _secureStorage.saveAccessToken(auth.token!);
    }
    await _secureStorage.saveUserId(auth.user.id.toString());
  }

  UserModel? getCachedUser() {
    final cachedJson = _cache.cachedUserJson;
    if (cachedJson == null || cachedJson.isEmpty) return null;
    try {
      final decoded = jsonDecode(cachedJson);
      return decoded is Map ? UserModel.fromJson(_mapData(decoded)) : null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> isLoggedIn() async => await _secureStorage.hasValidSession();

  static Map<String, dynamic> _responseMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }
    throw FormatException('Laravel response must be a JSON object');
  }

  static Map<String, dynamic> _mapData(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }
    throw FormatException('Laravel data must be a JSON object');
  }
}
