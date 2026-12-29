import 'package:equatable/equatable.dart';
import 'borrow_order_item_model.dart';
import 'json_parsers.dart';

/// Matches Laravel `BorrowOrder::STATUS_*` enum values.
enum BorrowOrderStatus {
  preparing('preparing'),
  shipped('shipped'),
  received('received');

  final String apiValue;
  const BorrowOrderStatus(this.apiValue);

  static BorrowOrderStatus fromApi(dynamic raw) {
    final value = raw?.toString().toLowerCase().trim() ?? '';
    return BorrowOrderStatus.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => BorrowOrderStatus.preparing,
    );
  }
}

/// Matches Laravel `BorrowOrder::PAYMENT_*` enum values.
enum OrderPaymentStatus {
  unpaid('unpaid'),
  paid('paid');

  final String apiValue;
  const OrderPaymentStatus(this.apiValue);

  static OrderPaymentStatus fromApi(dynamic raw) {
    final value = raw?.toString().toLowerCase().trim() ?? '';
    return OrderPaymentStatus.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => OrderPaymentStatus.unpaid,
    );
  }
}

/// Matches Laravel `BorrowOrderResource`:
/// `{ id, user_id, location, payment_info, status, payment_status, created_at, updated_at, items? }`.
class BorrowOrderModel extends Equatable {
  final int id;
  final int userId;
  final String location;
  final String paymentInfo;
  final BorrowOrderStatus status;
  final OrderPaymentStatus paymentStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<BorrowOrderItemModel> items;

  const BorrowOrderModel({
    required this.id,
    required this.userId,
    required this.location,
    required this.paymentInfo,
    required this.status,
    required this.paymentStatus,
    this.createdAt,
    this.updatedAt,
    this.items = const [],
  });

  factory BorrowOrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final parsedItems = rawItems is List
        ? rawItems
            .whereType<Map<String, dynamic>>()
            .map(BorrowOrderItemModel.fromJson)
            .toList()
        : const <BorrowOrderItemModel>[];

    return BorrowOrderModel(
      id: JsonParsers.asInt(json['id']),
      userId: JsonParsers.asInt(json['user_id']),
      location: JsonParsers.asString(json['location']),
      paymentInfo: JsonParsers.asString(json['payment_info']),
      status: BorrowOrderStatus.fromApi(json['status']),
      paymentStatus: OrderPaymentStatus.fromApi(json['payment_status']),
      createdAt: JsonParsers.asDateTime(json['created_at']),
      updatedAt: JsonParsers.asDateTime(json['updated_at']),
      items: parsedItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'location': location,
      'payment_info': paymentInfo,
      'status': status.apiValue,
      'payment_status': paymentStatus.apiValue,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      'items': items.map((e) => e.toJson()).toList(),
    };
  }

  BorrowOrderModel copyWith({
    int? id,
    int? userId,
    String? location,
    String? paymentInfo,
    BorrowOrderStatus? status,
    OrderPaymentStatus? paymentStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<BorrowOrderItemModel>? items,
  }) {
    return BorrowOrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      location: location ?? this.location,
      paymentInfo: paymentInfo ?? this.paymentInfo,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        location,
        paymentInfo,
        status,
        paymentStatus,
        createdAt,
        updatedAt,
        items,
      ];
}

/// Single item entry for `POST /api/orders`.
/// Matches Laravel `StoreBorrowOrderRequest` (`items.*`).
class CreateBorrowOrderItemRequestModel extends Equatable {
  final int bookId;
  final int quantity;
  final DateTime dueDate;

  const CreateBorrowOrderItemRequestModel({
    required this.bookId,
    this.quantity = 1,
    required this.dueDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'book_id': bookId,
      'quantity': quantity,
      'due_date': JsonParsers.toApiDate(dueDate),
    };
  }

  @override
  List<Object?> get props => [bookId, quantity, dueDate];
}

/// Request payload for `POST /api/orders`.
/// Matches Laravel `StoreBorrowOrderRequest`: `{ location, payment_info, items }`.
class CreateBorrowOrderRequestModel extends Equatable {
  final String location;
  final String paymentInfo;
  final List<CreateBorrowOrderItemRequestModel> items;

  const CreateBorrowOrderRequestModel({
    required this.location,
    required this.paymentInfo,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'location': location.trim(),
      'payment_info': paymentInfo.trim(),
      'items': items.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [location, paymentInfo, items];
}
