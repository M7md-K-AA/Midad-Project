import 'package:midad_project/core/constants/app_strings.dart';

/// Matches Laravel `BorrowOrder::STATUS_*` enum values.
enum BorrowingStatus {
  preparing('preparing'),
  shipped('shipped'),
  received('received');

  final String apiValue;
  const BorrowingStatus(this.apiValue);

  static BorrowingStatus fromApi(dynamic raw) {
    final value = raw?.toString().toLowerCase().trim() ?? '';
    return BorrowingStatus.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => BorrowingStatus.preparing,
    );
  }

  String get labelKey {
    switch (this) {
      case BorrowingStatus.preparing:
        return AppStrings.statusPreparing;
      case BorrowingStatus.shipped:
        return AppStrings.statusShipped;
      case BorrowingStatus.received:
        return AppStrings.statusReceived;
    }
  }
}
