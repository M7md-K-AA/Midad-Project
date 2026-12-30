import 'package:midad_project/core/errors/api_exception.dart';
import 'package:midad_project/core/network/dio_client.dart';
import 'package:midad_project/core/resources/app_url.dart';
import 'package:midad_project/models/models.dart';

class BookService {
  final DioClient _client;
  BookService(this._client);

  Future<ApiResponse<List<BookModel>>> getBooks({
    int? categoryId,
    String? search,
  }) async {
    try {
      final queryParameters = <String, dynamic>{};
      if (categoryId != null) queryParameters['category_id'] = categoryId;
      if (search != null && search.trim().isNotEmpty) {
        queryParameters['search'] = search.trim();
      }

      final response = await _client.get<dynamic>(
        AppUrl.books,
        queryParameters: queryParameters,
      );
      final json = _map(response.data);
      final rawData = json['data'];
      final books = rawData is List
          ? rawData
              .whereType<Map>()
              .map((item) => BookModel.fromJson(_map(item)))
              .toList()
          : const <BookModel>[];
      return ApiResponse<List<BookModel>>(
        message: JsonParsers.asString(json['message']),
        data: books,
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException.parsingError();
    }
  }

  Future<ApiResponse<BookModel>> getBookDetails(int id) async {
    return getBook(id);
  }

  Future<ApiResponse<BookModel>> getBook(int id) async {
    try {
      final response = await _client.get<dynamic>(AppUrl.bookDetails(id));
      final json = _map(response.data);
      return ApiResponse<BookModel>.fromJson(
        json,
        (data) => BookModel.fromJson(_map(data)),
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

typedef BooksService = BookService;
