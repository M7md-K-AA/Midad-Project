import 'package:midad_project/core/di/service_locator.dart';
import 'package:midad_project/core/services/secure_storage_service.dart';

class ServiceHelper {
  ServiceHelper._();

  static Future<Map<String, String>> getHeaders({
    bool isNeedToken = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (isNeedToken) {
      final token = await sl<SecureStorageService>().getAccessToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }
}
