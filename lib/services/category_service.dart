import 'package:midad_project/core/errors/api_exception.dart';
import 'package:midad_project/core/network/dio_client.dart';
import 'package:midad_project/core/resources/app_url.dart';
import 'package:midad_project/models/models.dart';

class CategoryService {
  final DioClient _client;
  CategoryService(this._client);

  Future<ApiResponse<List<CategoryModel>>> getCategories() async {
    try {
      final response = await _client.get<dynamic>(AppUrl.categories);
      final json = _map(response.data);
      final rawData = json['data'];
      final categories = rawData is List
          ? rawData
              .whereType<Map>()
              .map((item) => CategoryModel.fromJson(_map(item)))
              .toList()
          : const <CategoryModel>[];
      return ApiResponse<List<CategoryModel>>(
        message: JsonParsers.asString(json['message']),
        data: categories,
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }

  }

  Future<ApiResponse<CategoryModel>> getCategoryDetails(int id) async {
    return getCategory(id);
  }

  Future<ApiResponse<CategoryModel>> getCategory(int id) async {
    try {
      final response =
          await _client.get<dynamic>(AppUrl.categoryDetails(id));
      final json = _map(response.data);
      return ApiResponse<CategoryModel>.fromJson(
        json,
        (data) => CategoryModel.fromJson(_map(data)),
      );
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

typedef CategoriesService = CategoryService;
