import 'package:midad_project/core/errors/api_exception.dart';
import 'package:midad_project/core/network/dio_client.dart';
import 'package:midad_project/core/resources/app_url.dart';
import 'package:midad_project/models/models.dart';

class NotificationService {
  final DioClient _client;
  NotificationService(this._client);

  Future<ApiResponse<List<NotificationModel>>> getNotifications() async {
    try {
      final response = await _client.get<dynamic>(AppUrl.notifications);
      final json = _map(response.data);
      final rawData = json['data'];
      final notifications = rawData is List
          ? rawData
                .whereType<Map>()
                .map((item) => NotificationModel.fromJson(_map(item)))
                .toList()
          : const <NotificationModel>[];
      return ApiResponse<List<NotificationModel>>(
        message: JsonParsers.asString(json['message']),
        data: notifications,
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<ApiResponse<dynamic>> markAsRead(String id) async {
    try {
      final response = await _client.patch<dynamic>(
        AppUrl.notificationRead(id),
      );
      return ApiResponse<dynamic>.fromJson(_map(response.data));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<ApiResponse<dynamic>> markNotificationAsRead(String id) =>
      markAsRead(id);

  Future<ApiResponse<dynamic>> markAllAsRead() async {
    try {
      final response = await _client.patch<dynamic>(
        AppUrl.notificationsReadAll,
      );
      return ApiResponse<dynamic>.fromJson(_map(response.data));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<ApiResponse<dynamic>> markAllNotificationsAsRead() => markAllAsRead();

  static Map<String, dynamic> _map(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }
    throw FormatException('Expected JSON object');
  }
}
