import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/enums/borrowing_status.dart';
import 'package:midad_project/models/app_notification_model.dart';
import 'package:midad_project/models/book_model.dart';
import 'package:midad_project/models/borrowing_model.dart';

/// Temporary dummy data for the UI layer. Replace with BLoC / API data later.
/// Temporary UI placeholder model — to be replaced with backend DTOs.
class DummyData {
  DummyData._();

  static const String userFullName = 'Tariq Al-Hassan';
  static const String userFirstName = 'Tariq';
  static const String userEmail = 'tariq.hassan@midad.edu';
  static const String userPhone = '0931234567';
  static const String userMemberId = '2026-4419';

  static const Book alMuqaddimah = Book(
    id: '1',
    title: 'Al-Muqaddimah',
    originalTitle: 'مقدمة ابن خلدون',
    author: 'Ibn Khaldun',
    category: 'History',
    rating: 4.9,
    ratingsCount: 128,
    copiesAvailable: 3,
    loanDays: 14,
    shelf: 'B-14',
    language: 'AR / EN',
    editionYear: 1377,
    price: 18.50,
    synopsis:
        'Written in 1377 by the North African polymath Ibn Khaldun, Al-Muqaddimah is a foundational work on universal history, sociology, economics, and historiography. This annotated university edition includes side-by-side Arabic text and scholarly commentary.',
  );

  static const Book cleanArchitecture = Book(
    id: '2',
    title: 'Clean Architecture',
    author: 'Robert C. Martin',
    category: 'Computer Science',
    rating: 4.8,
    ratingsCount: 96,
    copiesAvailable: 2,
    loanDays: 14,
    shelf: 'D-02',
    language: 'EN',
    editionYear: 2017,
    price: 24.00,
    synopsis:
        'A practical guide to software design. The book explains how to separate business rules from frameworks and how to build systems that are easy to test, change, and maintain.',
  );

  static const Book kitabAlManazir = Book(
    id: '3',
    title: 'Kitab al-Manazir',
    originalTitle: 'كتاب المناظر',
    author: 'Ibn al-Haytham',
    category: 'History',
    rating: 4.9,
    ratingsCount: 74,
    copiesAvailable: 1,
    loanDays: 14,
    shelf: 'B-09',
    language: 'AR / EN',
    editionYear: 1021,
    price: 21.75,
    synopsis:
        'A landmark work on optics and vision by Ibn al-Haytham. It studies light, reflection, refraction, and how the eye sees objects.',
  );

  static const Book calligraphyHeritage = Book(
    id: '4',
    title: 'Calligraphy Heritage',
    author: 'Dr. Layla Al-Mansoor',
    category: 'Arts',
    rating: 4.7,
    ratingsCount: 52,
    copiesAvailable: 4,
    loanDays: 14,
    shelf: 'A-04',
    language: 'AR / EN',
    editionYear: 2020,
    price: 15.00,
    synopsis:
        'A visual study of Arabic calligraphy through the centuries. It covers scripts, tools, and the history of book making in the region.',
  );

  static const Book foundationsOfIslamicThought = Book(
    id: '5',
    title: 'Foundations of Islamic Thought',
    author: 'Al-Farabi',
    category: 'Philosophy',
    rating: 4.8,
    ratingsCount: 61,
    copiesAvailable: 2,
    loanDays: 14,
    shelf: 'C-11',
    language: 'AR / EN',
    editionYear: 950,
    price: 19.25,
    synopsis:
        'A selection of texts by Al-Farabi on logic, politics, and the place of knowledge in society. This edition includes a modern introduction.',
  );

  static const List<Book> allBooks = [
    alMuqaddimah,
    cleanArchitecture,
    kitabAlManazir,
    calligraphyHeritage,
    foundationsOfIslamicThought,
  ];

  static const List<Book> featuredBooks = [
    alMuqaddimah,
    cleanArchitecture,
    kitabAlManazir,
  ];

  static const List<Book> recentlyAdded = [
    calligraphyHeritage,
    foundationsOfIslamicThought,
  ];

  static const List<Book> cartBooks = [
    alMuqaddimah,
    cleanArchitecture,
  ];

  static const List<String> recentSearches = [
    'Ibn Khaldun',
    'Software Architecture',
    'Optics',
  ];

  static List<Borrowing> borrowings() {
    final now = DateTime.now();
    return [
      Borrowing(
        book: alMuqaddimah,
        status: BorrowingStatus.preparing,
        dueDate: now.add(const Duration(days: 14)),
        pickupDate: now,
        pickupDesk: '2',
      ),
      Borrowing(
        book: cleanArchitecture,
        status: BorrowingStatus.shipped,
        dueDate: now.add(const Duration(days: 2)),
        pickupDate: now.subtract(const Duration(days: 12)),
      ),
      Borrowing(
        book: calligraphyHeritage,
        status: BorrowingStatus.shipped,
        dueDate: DateTime(now.year + 1, 1, 9),
        pickupDate: now.subtract(const Duration(days: 5)),
      ),
      Borrowing(
        book: kitabAlManazir,
        status: BorrowingStatus.received,
        returnedDate: DateTime(now.year, 12, 24),
      ),
    ];
  }

  static List<AppNotification> notifications() {
    return [
      AppNotification(
        titleKey: AppStrings.notificationReturnTitle,
        bodyKey: AppStrings.notificationReturnBody,
        icon: Icons.schedule_rounded,
        timeKey: AppStrings.time2hAgo,
        isToday: true,
      ),
      AppNotification(
        titleKey: AppStrings.notificationPickupTitle,
        bodyKey: AppStrings.notificationPickupBody,
        icon: Icons.inventory_2_outlined,
        timeKey: AppStrings.time5hAgo,
        isToday: true,
      ),
      AppNotification(
        titleKey: AppStrings.notificationReturnedTitle,
        bodyKey: AppStrings.notificationReturnedBody,
        icon: Icons.check_circle_outline_rounded,
        date: DateTime(DateTime.now().year, 12, 24),
        isToday: false,
      ),
    ];
  }
}
