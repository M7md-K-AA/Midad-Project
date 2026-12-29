import 'package:equatable/equatable.dart';
import 'json_parsers.dart';

/// Inner `data` payload of Laravel `NotificationResource`.
/// Supports both `ReturnReminderNotification` and `NewOrderNotification`.
class NotificationDataModel extends Equatable {
  final String title;
  final String message;
  final int? orderId;
  final int? borrowerId;
  final int? orderItemId;
  final int? bookId;
  final String? bookName;
  final DateTime? dueDate;
  final int? daysRemaining;

  const NotificationDataModel({
    required this.title,
    required this.message,
    this.orderId,
    this.borrowerId,
    this.orderItemId,
    this.bookId,
    this.bookName,
    this.dueDate,
    this.daysRemaining,
  });

  factory NotificationDataModel.fromJson(Map<String, dynamic> json) {
    return NotificationDataModel(
      title: JsonParsers.asString(json['title']),
      message: JsonParsers.asString(json['message']),
      orderId: JsonParsers.asIntOrNull(json['order_id']),
      borrowerId: JsonParsers.asIntOrNull(json['borrower_id']),
      orderItemId: JsonParsers.asIntOrNull(json['order_item_id']),
      bookId: JsonParsers.asIntOrNull(json['book_id']),
      bookName: JsonParsers.asStringOrNull(json['book_name']),
      dueDate: JsonParsers.asDateTime(json['due_date']),
      daysRemaining: JsonParsers.asIntOrNull(json['days_remaining']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'message': message,
      if (orderId != null) 'order_id': orderId,
      if (borrowerId != null) 'borrower_id': borrowerId,
      if (orderItemId != null) 'order_item_id': orderItemId,
      if (bookId != null) 'book_id': bookId,
      if (bookName != null) 'book_name': bookName,
      if (dueDate != null) 'due_date': JsonParsers.toApiDate(dueDate!),
      if (daysRemaining != null) 'days_remaining': daysRemaining,
    };
  }

  @override
  List<Object?> get props => [
        title,
        message,
        orderId,
        borrowerId,
        orderItemId,
        bookId,
        bookName,
        dueDate,
        daysRemaining,
      ];
}

/// Matches Laravel `NotificationResource`:
/// `{ id (uuid), type, notifiable_type, notifiable_id, data, read_at, created_at, updated_at }`.
class NotificationModel extends Equatable {
  final String id;
  final String type;
  final String notifiableType;
  final int notifiableId;
  final NotificationDataModel data;
  final DateTime? readAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.notifiableType,
    required this.notifiableId,
    required this.data,
    this.readAt,
    this.createdAt,
    this.updatedAt,
  });

  bool get isRead => readAt != null;
  bool get isReturnReminder => type.contains('ReturnReminderNotification');
  bool get isNewOrder => type.contains('NewOrderNotification');

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return NotificationModel(
      id: JsonParsers.asString(json['id']),
      type: JsonParsers.asString(json['type']),
      notifiableType: JsonParsers.asString(json['notifiable_type']),
      notifiableId: JsonParsers.asInt(json['notifiable_id']),
      data: NotificationDataModel.fromJson(rawData),
      readAt: JsonParsers.asDateTime(json['read_at']),
      createdAt: JsonParsers.asDateTime(json['created_at']),
      updatedAt: JsonParsers.asDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'notifiable_type': notifiableType,
      'notifiable_id': notifiableId,
      'data': data.toJson(),
      'read_at': readAt?.toIso8601String(),
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  NotificationModel copyWith({
    String? id,
    String? type,
    String? notifiableType,
    int? notifiableId,
    NotificationDataModel? data,
    DateTime? readAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      type: type ?? this.type,
      notifiableType: notifiableType ?? this.notifiableType,
      notifiableId: notifiableId ?? this.notifiableId,
      data: data ?? this.data,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        notifiableType,
        notifiableId,
        data,
        readAt,
        createdAt,
        updatedAt,
      ];
}
