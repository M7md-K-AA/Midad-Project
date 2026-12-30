import 'package:flutter/material.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/core/widgets/success_page.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/pages/auth/change_password_page.dart';
import 'package:midad_project/pages/auth/forgot_password_page.dart';
import 'package:midad_project/pages/auth/login_page.dart';
import 'package:midad_project/pages/auth/otp_page.dart';
import 'package:midad_project/pages/auth/register_page.dart';
import 'package:midad_project/pages/auth/reset_password_page.dart';
import 'package:midad_project/pages/books/book_booking_page.dart';
import 'package:midad_project/pages/books/book_details_page.dart';
import 'package:midad_project/pages/books/view_all_books_page.dart';
import 'package:midad_project/pages/borrowings/my_borrowings_page.dart';
import 'package:midad_project/pages/cart/cart_page.dart';
import 'package:midad_project/pages/favorites/favorites_page.dart';
import 'package:midad_project/pages/home/home_page.dart';
import 'package:midad_project/pages/notifications/notifications_page.dart';
import 'package:midad_project/pages/onboarding/onboarding_page.dart';
import 'package:midad_project/pages/profile/about_library_page.dart';
import 'package:midad_project/pages/profile/account_info_page.dart';
import 'package:midad_project/pages/profile/profile_page.dart';
import 'package:midad_project/pages/search/search_page.dart';
import 'package:midad_project/pages/settings/settings_page.dart';
import 'package:midad_project/pages/shell/main_shell_page.dart';
import 'package:midad_project/pages/splash_page.dart';

class ResetPasswordArgs {
  final String phone;
  final String resetToken;

  const ResetPasswordArgs({required this.phone, required this.resetToken});
}

class ViewAllBooksArgs {
  final String? title;
  final List<BookModel>? books;

  const ViewAllBooksArgs({this.title, this.books});
}

class AppRouter {
  AppRouter._();

  static List<BookModel>? _booksFromArgs(Object? args) {
    if (args is List<BookModel>) return args;
    if (args is BookModel) return [args];
    return null;
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(
          builder: (_) => const SplashPage(),
          settings: settings,
        );

      // Batch 1 — Onboarding & Auth
      case AppRoutes.onboarding:
        return MaterialPageRoute(
          builder: (_) => const OnboardingPage(),
          settings: settings,
        );
      case AppRoutes.login:
        return MaterialPageRoute(
          builder: (_) => const LoginPage(),
          settings: settings,
        );
      case AppRoutes.register:
        return MaterialPageRoute(
          builder: (_) => const RegisterPage(),
          settings: settings,
        );
      case AppRoutes.forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordPage(),
          settings: settings,
        );
      case AppRoutes.otp:
        final args = settings.arguments;
        final otpArgs = args is OtpPageArgs
            ? args
            : OtpPageArgs(phone: args is String ? args : null);
        return MaterialPageRoute(
          builder: (_) =>
              OtpPage(phone: otpArgs.phone, purpose: otpArgs.purpose),
          settings: settings,
        );
      case AppRoutes.resetPassword:
        final args = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => ResetPasswordPage(
            phone: args is ResetPasswordArgs ? args.phone : '',
            resetToken: args is ResetPasswordArgs ? args.resetToken : '',
          ),
          settings: settings,
        );

      case AppRoutes.success:
        final args = settings.arguments as SuccessPageArgs;
        return MaterialPageRoute(
          builder: (_) => SuccessPage(args: args),
          settings: settings,
        );

      // Batch 2 — Main Shell, Home, Notifications, View All Books
      case AppRoutes.mainShell:
        final args = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => MainShellPage(initialIndex: args is int ? args : 0),
          settings: settings,
        );
      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (_) => const HomePage(),
          settings: settings,
        );
      case AppRoutes.notifications:
        return MaterialPageRoute(
          builder: (_) => const NotificationsPage(),
          settings: settings,
        );
      case AppRoutes.viewAllBooks:
        final args = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => ViewAllBooksPage(
            title: args is ViewAllBooksArgs
                ? args.title
                : args is String
                ? args
                : null,
            books: args is ViewAllBooksArgs ? args.books : _booksFromArgs(args),
          ),
          settings: settings,
        );

      // Batch 3 — Book Details, Book Booking
      case AppRoutes.bookDetails:
        final args = settings.arguments;
        return MaterialPageRoute(
          builder: (_) =>
              BookDetailsPage(book: args is BookModel ? args : null),
          settings: settings,
        );
      case AppRoutes.bookBooking:
        return MaterialPageRoute(
          builder: (_) =>
              BookBookingPage(books: _booksFromArgs(settings.arguments)),
          settings: settings,
        );

      // Batch 4 — Search, Cart
      case AppRoutes.search:
        return MaterialPageRoute(
          builder: (_) => SearchPage(
            initialQuery: settings.arguments is String
                ? settings.arguments as String
                : '',
          ),
          settings: settings,
        );
      case AppRoutes.cart:
        return MaterialPageRoute(
          builder: (_) => const CartPage(),
          settings: settings,
        );

      // Batch 5 — Profile & Sub-pages
      case AppRoutes.profile:
        return MaterialPageRoute(
          builder: (_) => const ProfilePage(),
          settings: settings,
        );
      case AppRoutes.accountInfo:
        return MaterialPageRoute(
          builder: (_) => const AccountInfoPage(),
          settings: settings,
        );
      case AppRoutes.myBorrowings:
        return MaterialPageRoute(
          builder: (_) => const MyBorrowingsPage(),
          settings: settings,
        );
      case AppRoutes.favorites:
        return MaterialPageRoute(
          builder: (_) => const FavoritesPage(),
          settings: settings,
        );
      case AppRoutes.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsPage(),
          settings: settings,
        );
      case AppRoutes.changePassword:
        return MaterialPageRoute(
          builder: (_) => const ChangePasswordPage(),
          settings: settings,
        );
      case AppRoutes.aboutLibrary:
        return MaterialPageRoute(
          builder: (_) => const AboutLibraryPage(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => ParchmentScaffold(
            body: Center(
              child: Text('Route not registered yet: ${settings.name}'),
            ),
          ),
        );
    }
  }
}
