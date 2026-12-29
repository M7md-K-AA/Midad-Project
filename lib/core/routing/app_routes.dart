class AppRoutes {
  AppRoutes._();

  // Onboarding & Auth Flow
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String otp = '/otp';
  static const String resetPassword = '/reset-password';
  static const String success = '/success';

  // Main Navigation Shell & Tabs
  static const String mainShell = '/main';
  static const String home = '/home';
  static const String search = '/search';
  static const String cart = '/cart';
  static const String profile = '/profile';

  // Books & Borrowing Flow
  static const String notifications = '/notifications';
  static const String viewAllBooks = '/view-all-books';
  static const String bookDetails = '/book-details';
  static const String bookBooking = '/book-booking';

  // Profile Sub-pages
  static const String accountInfo = '/account-info';
  static const String myBorrowings = '/my-borrowings';
  static const String favorites = '/favorites';
  static const String settings = '/settings';
  static const String changePassword = '/change-password';
  static const String aboutLibrary = '/about-library';
}
