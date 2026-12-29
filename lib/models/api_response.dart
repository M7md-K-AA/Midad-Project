import 'package:equatable/equatable.dart';
import 'json_parsers.dart';

/// Standard Laravel API envelope: `{ "message": "...", "data": ... }`.
class ApiResponse<T> extends Equatable {
  final String message;
  final T? data;

  const ApiResponse({
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json)? fromData,
  ) {
    final rawData = json['data'];
    return ApiResponse<T>(
      message: JsonParsers.asString(json['message']),
      data: rawData != null && fromData != null ? fromData(rawData) : rawData as T?,
    );
  }

  @override
  List<Object?> get props => [message, data];
}
