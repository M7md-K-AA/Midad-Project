import 'package:midad_project/core/errors/api_exception.dart';
import 'package:midad_project/core/network/dio_client.dart';
import 'package:midad_project/core/resources/app_url.dart';
import 'package:midad_project/models/models.dart';

class FavoriteService {
  final DioClient _client;
  FavoriteService(this._client);

  Future<ApiResponse<List<BookModel>>> getFavorites() async {
    try {
      final response = await _client.get<dynamic>(AppUrl.favorites);
      final json = _map(response.data);
      final rawData = json['data'];
      final favorites = rawData is List
          ? rawData
              .whereType<Map>()
              .map((item) => BookModel.fromJson(_map(item)))
              .toList()
          : const <BookModel>[];
      return ApiResponse<List<BookModel>>(
        message: JsonParsers.asString(json['message']),
        data: favorites,
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }

  }

  Future<ApiResponse<dynamic>> addFavorite(int bookId) async {
    try {
      final response =
          await _client.post<dynamic>(AppUrl.favoriteItem(bookId));
      return ApiResponse<dynamic>.fromJson(_map(response.data));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<ApiResponse<dynamic>> removeFavorite(int bookId) async {
    try {
      final response =
          await _client.delete<dynamic>(AppUrl.favoriteItem(bookId));
      return ApiResponse<dynamic>.fromJson(_map(response.data));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<ApiResponse<dynamic>> toggleFavorite(int bookId) => addFavorite(bookId);

  static Map<String, dynamic> _map(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }
    throw FormatException('Expected JSON object');
  }
}

typedef FavoritesService = FavoriteService;
