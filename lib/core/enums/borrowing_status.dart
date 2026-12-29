import 'package:midad_project/core/constants/app_strings.dart';

enum BorrowingStatus {
  pending,
  active,
  returned,
  overdue,
  cancelled;

  String get labelKey {
    switch (this) {
      case BorrowingStatus.pending:
        return AppStrings.statusPending;
      case BorrowingStatus.active:
        return AppStrings.statusActive;
      case BorrowingStatus.returned:
        return AppStrings.statusReturned;
      case BorrowingStatus.overdue:
        return AppStrings.statusOverdue;
      case BorrowingStatus.cancelled:
        return AppStrings.statusCancelled;
    }
  }
}
