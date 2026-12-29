import 'package:equatable/equatable.dart';
import 'json_parsers.dart';

/// Matches Laravel `UserResource`:
/// `{ id, name, phone, role, created_at, updated_at }`.
class UserModel extends Equatable {
  final int id;
  final String name;
  final String phone;
  final String role;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.createdAt,
    this.updatedAt,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isBorrower => role.toLowerCase() == 'borrower';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: JsonParsers.asInt(json['id']),
      name: JsonParsers.asString(json['name']),
      phone: JsonParsers.asString(json['phone']),
      role: JsonParsers.asString(json['role'], fallback: 'borrower'),
      createdAt: JsonParsers.asDateTime(json['created_at']),
      updatedAt: JsonParsers.asDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'role': role,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? phone,
    String? role,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, name, phone, role, createdAt, updatedAt];
}
