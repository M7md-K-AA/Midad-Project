class AppUrl {
  AppUrl._();

  /// Localhost base URL — fill this in once your local backend address is ready.
  /// Tips:
  /// - Physical device via USB (`adb reverse tcp:8000 tcp:8000`): "http://127.0.0.1:8000/api"
  /// - Android Emulator: "http://10.0.2.2:8000/api"
  /// - Same Wi-Fi: "http://192.168.1.X:8000/api"
  static const String baseUrl = "";

  // Auth Endpoints
  static const String register = "/auth/register";
  static const String login = "/auth/login";
  static const String logout = "/auth/logout";
  static const String changePassword = "/auth/change-password";
  static const String forgotPassword = "/auth/forgot-password";
  static const String verifyCode = "/auth/verify-code";
  static const String resetPassword = "/auth/reset-password";

  // Categories
  static const String categories = "/categories";
  static String categoryDetails(int id) => "/categories/$id";

  // Books (supports ?category_id=&search= query params)
  static const String books = "/books";
  static String bookDetails(int id) => "/books/$id";

  // Borrow Orders
  static const String orders = "/orders";
  static String orderDetails(int id) => "/orders/$id";
  static String orderStatus(int id) => "/orders/$id/status";
  static String orderPaymentStatus(int id) => "/orders/$id/payment-status";

  // Favorites
  static const String favorites = "/favorites";
  static String favoriteItem(int bookId) => "/favorites/$bookId";

  // Notifications
  static const String notifications = "/notifications";
  static String notificationRead(String id) => "/notifications/$id/read";
  static const String notificationsReadAll = "/notifications/read-all";

  // Reports (Admin)
  static const String reportOrders = "/reports/orders";
  static const String reportBorrowedBooks = "/reports/borrowed-books";
}