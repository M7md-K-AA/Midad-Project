import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/errors/failures.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException({required this.message, this.statusCode});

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
    if (data is Map<String, dynamic>) {
      if (data['message'] is String && (data['message'] as String).isNotEmpty) {
        return data['message'] as String;
      }
      if (data['error'] is String && (data['error'] as String).isNotEmpty) {
        return data['error'] as String;
      }
    }
    return null;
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
