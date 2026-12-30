import 'package:midad_project/core/errors/api_exception.dart';
import 'package:midad_project/core/network/dio_client.dart';
import 'package:midad_project/core/resources/app_url.dart';
import 'package:midad_project/models/models.dart';

class BorrowOrderService {
  final DioClient _client;
  BorrowOrderService(this._client);

  Future<List<BorrowOrderModel>> getOrders() async {
    try {
      final response = await _client.get<dynamic>(AppUrl.orders);
      final json = _map(response.data);
      final rawData = json['data'];
      return rawData is List
          ? rawData
                .whereType<Map>()
                .map((item) => BorrowOrderModel.fromJson(_map(item)))
                .toList()
          : const <BorrowOrderModel>[];
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<BorrowOrderModel> getOrderById(int id) async {
    try {
      final response = await _client.get<dynamic>(AppUrl.orderDetails(id));
      final json = _map(response.data);
      final rawData = json['data'];
      return BorrowOrderModel.fromJson(_map(rawData));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<BorrowOrderModel> createOrder(
    CreateBorrowOrderRequestModel request,
  ) async {
    try {
      final response = await _client.post<dynamic>(
        AppUrl.orders,
        data: request.toJson(),
      );
      final json = _map(response.data);
      final rawData = json['data'];
      return BorrowOrderModel.fromJson(_map(rawData));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  static Map<String, dynamic> _map(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }
    throw FormatException('Expected JSON object');
  }
}
