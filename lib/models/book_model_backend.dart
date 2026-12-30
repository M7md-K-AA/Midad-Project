import 'package:equatable/equatable.dart';
import 'category_model.dart';
import 'json_parsers.dart';

/// Pivot metadata returned inside `BookResource` when fetched from `GET /api/favorites`.
class FavoritePivotModel extends Equatable {
  final int userId;
  final int bookId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const FavoritePivotModel({
    required this.userId,
    required this.bookId,
    this.createdAt,
    this.updatedAt,
  });

  factory FavoritePivotModel.fromJson(Map<String, dynamic> json) {
    return FavoritePivotModel(
      userId: JsonParsers.asInt(json['user_id']),
      bookId: JsonParsers.asInt(json['book_id']),
      createdAt: JsonParsers.asDateTime(json['created_at']),
      updatedAt: JsonParsers.asDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'book_id': bookId,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [userId, bookId, createdAt, updatedAt];
}

/// Matches Laravel `BookResource`:
/// `{ id, category_id, name, author, description, price, quantity, created_at, updated_at, category?, pivot? }`.
class BookModel extends Equatable {
  final int id;
  final int categoryId;
  final String name;
  final String author;
  final String? description;
  final double price;
  final int quantity;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final CategoryModel? category;
  final FavoritePivotModel? favoritePivot;

  const BookModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.author,
    this.description,
    required this.price,
    required this.quantity,
    this.createdAt,
    this.updatedAt,
    this.category,
    this.favoritePivot,
  });

  bool get isAvailable => quantity > 0;
  bool get isFavorited => favoritePivot != null;

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: JsonParsers.asInt(json['id']),
      categoryId: JsonParsers.asInt(json['category_id']),
      name: JsonParsers.asString(json['name']),
      author: JsonParsers.asString(json['author']),
      description: JsonParsers.asStringOrNull(json['description']),
      price: JsonParsers.asDouble(json['price']),
      quantity: JsonParsers.asInt(json['quantity']),
      createdAt: JsonParsers.asDateTime(json['created_at']),
      updatedAt: JsonParsers.asDateTime(json['updated_at']),
      category: json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      favoritePivot: json['pivot'] is Map<String, dynamic>
          ? FavoritePivotModel.fromJson(json['pivot'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'author': author,
      'description': description,
      'price': price,
      'quantity': quantity,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (category != null) 'category': category!.toJson(),
      if (favoritePivot != null) 'pivot': favoritePivot!.toJson(),
    };
  }

  BookModel copyWith({
    int? id,
    int? categoryId,
    String? name,
    String? author,
    String? description,
    double? price,
    int? quantity,
    DateTime? createdAt,
    DateTime? updatedAt,
    CategoryModel? category,
    FavoritePivotModel? favoritePivot,
  }) {
    return BookModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      author: author ?? this.author,
      description: description ?? this.description,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
      favoritePivot: favoritePivot ?? this.favoritePivot,
    );
  }

  @override
  List<Object?> get props => [
        id,
        categoryId,
        name,
        author,
        description,
        price,
        quantity,
        createdAt,
        updatedAt,
        category,
        favoritePivot,
      ];
}
