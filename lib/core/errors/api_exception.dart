import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/errors/failures.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, List<String>>? validationErrors;
  Map<String, List<String>>? get errors => validationErrors;

  const ApiException({
    required this.message,
    this.statusCode,
    this.validationErrors,
  });

  factory ApiException.parsingError([Object? error]) {
    return ApiException(message: AppStrings.somethingWentWrong.tr());
  }

  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ApiException(message: AppStrings.errTimeout.tr());
      case DioExceptionType.connectionError:
        return ApiException(message: AppStrings.errNoInternet.tr());
      case DioExceptionType.cancel:
        return ApiException(message: AppStrings.errCancelled.tr());
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final serverMsg = _extractServerMessage(e.response?.data);
        final data = e.response?.data;
        final validationErrors = statusCode == 422
            ? _extractValidationErrors(data)
            : null;
        if (validationErrors != null && validationErrors.isNotEmpty) {
          return ApiException(
            statusCode: statusCode,
            message: serverMsg ?? validationErrors.values.first.first,
            validationErrors: validationErrors,
          );
        }
        if (serverMsg == null &&
            data is Map &&
            data['data'] is Map &&
            (data['data'] as Map)['message'] is String) {
          final nestedMessage = ((data['data'] as Map)['message'] as String)
              .trim();
          if (nestedMessage.isNotEmpty) {
            return ApiException(statusCode: statusCode, message: nestedMessage);
          }
        }
        return ApiException(
          statusCode: statusCode,
          message: serverMsg ?? _messageFromStatusCode(statusCode),
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return ApiException(message: AppStrings.somethingWentWrong.tr());
    }
  }

  static String? _extractServerMessage(dynamic data) {
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map) {
        for (final value in errors.values) {
          if (value is List) {
            final first = value
                .whereType<String>()
                .map((item) => item.trim())
                .firstWhere((item) => item.isNotEmpty, orElse: () => '');
            if (first.isNotEmpty) return first;
          } else if (value is String && value.trim().isNotEmpty) {
            return value.trim();
          }
        }
      }
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
      final error = data['error'];
      if (error is String && error.trim().isNotEmpty) {
        return error.trim();
      }
    }
    return null;
  }

  static Map<String, List<String>>? _extractValidationErrors(dynamic data) {
    if (data is! Map) return null;
    final rawErrors = data['errors'];
    if (rawErrors is! Map) return null;

    final parsed = <String, List<String>>{};
    rawErrors.forEach((key, value) {
      if (value is List) {
        parsed[key.toString()] = value
            .whereType<String>()
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList();
      } else if (value is String && value.trim().isNotEmpty) {
        parsed[key.toString()] = [value.trim()];
      }
    });
    return parsed.isEmpty ? null : parsed;
  }

  static String _messageFromStatusCode(int? statusCode) {
    switch (statusCode) {
      case 401:
        return AppStrings.errUnauthorized.tr();
      case 403:
        return AppStrings.errForbidden.tr();
      case 404:
        return AppStrings.errNotFound.tr();
      case 500:
      case 502:
      case 503:
        return AppStrings.errServer.tr();
      default:
        return AppStrings.somethingWentWrong.tr();
    }
  }

  Failure toFailure() => ServerFailure(message, statusCode: statusCode);

  @override
  String toString() => 'ApiException($statusCode): $message';
}
