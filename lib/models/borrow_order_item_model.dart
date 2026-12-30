import 'package:equatable/equatable.dart';
import 'book_model_backend.dart';
import 'json_parsers.dart';

/// Matches Laravel `BorrowOrderItemResource`:
/// `{ id, borrow_order_id, book_id, quantity, due_date, created_at, updated_at, book? }`.
class BorrowOrderItemModel extends Equatable {
  final int id;
  final int borrowOrderId;
  final int bookId;
  final int quantity;
  final DateTime? dueDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final BookModel? book;

  const BorrowOrderItemModel({
    required this.id,
    required this.borrowOrderId,
    required this.bookId,
    required this.quantity,
    this.dueDate,
    this.createdAt,
    this.updatedAt,
    this.book,
  });

  factory BorrowOrderItemModel.fromJson(Map<String, dynamic> json) {
    return BorrowOrderItemModel(
      id: JsonParsers.asInt(json['id']),
      borrowOrderId: JsonParsers.asInt(json['borrow_order_id']),
      bookId: JsonParsers.asInt(json['book_id']),
      quantity: JsonParsers.asInt(json['quantity'], fallback: 1),
      dueDate: JsonParsers.asDateTime(json['due_date']),
      createdAt: JsonParsers.asDateTime(json['created_at']),
      updatedAt: JsonParsers.asDateTime(json['updated_at']),
      book: json['book'] is Map<String, dynamic>
          ? BookModel.fromJson(json['book'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'borrow_order_id': borrowOrderId,
      'book_id': bookId,
      'quantity': quantity,
      if (dueDate != null) 'due_date': JsonParsers.toApiDate(dueDate!),
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (book != null) 'book': book!.toJson(),
    };
  }

  BorrowOrderItemModel copyWith({
    int? id,
    int? borrowOrderId,
    int? bookId,
    int? quantity,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    BookModel? book,
  }) {
    return BorrowOrderItemModel(
      id: id ?? this.id,
      borrowOrderId: borrowOrderId ?? this.borrowOrderId,
      bookId: bookId ?? this.bookId,
      quantity: quantity ?? this.quantity,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      book: book ?? this.book,
    );
  }

  @override
  List<Object?> get props => [
        id,
        borrowOrderId,
        bookId,
        quantity,
        dueDate,
        createdAt,
        updatedAt,
        book,
      ];
}
