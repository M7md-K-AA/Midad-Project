import 'package:midad_project/core/enums/borrowing_status.dart';
import 'package:midad_project/models/book_model.dart';

/// Temporary UI placeholder model — to be replaced with backend DTOs.
///
/// Lightweight UI model for a borrowing / reservation record.
class Borrowing {
  final Book book;
  final BorrowingStatus status;
  final DateTime? dueDate;
  final DateTime? pickupDate;
  final String? pickupDesk;
  final DateTime? returnedDate;

  const Borrowing({
    required this.book,
    required this.status,
    this.dueDate,
    this.pickupDate,
    this.pickupDesk,
    this.returnedDate,
  });
}
