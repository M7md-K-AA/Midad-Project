import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:midad_project/blocs/auth_bloc/auth_bloc.dart';
import 'package:midad_project/blocs/blocs.dart';
import '../blocs/theme_bloc/theme_bloc.dart';
import '../network/dio_client.dart';
import '../services/cache_service.dart';
import '../services/notifications_service.dart';
import '../services/secure_storage_service.dart';
import 'package:midad_project/services/services.dart';

final GetIt sl = GetIt.instance;

/// Call `await initServiceLocator();` in `main()` before `runApp(...)`.
Future<void> initServiceLocator() async {
  // 1. External Dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  const secureStorage = FlutterSecureStorage();
  sl.registerLazySingleton<FlutterSecureStorage>(() => secureStorage);

  // 2. Core Services
  sl.registerLazySingleton<CacheService>(() => CacheService(sl()));
  sl.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(sl()),
  );
  sl.registerLazySingleton<NotificationsService>(() => NotificationsService());
  sl.registerLazySingleton<DioClient>(() => DioClient(sl()));

  // 3. Core BLoCs
  sl.registerFactory<ThemeBloc>(() => ThemeBloc(sl()));

  // 4. Feature Services (GitHub Copilot registers services here)
  sl.registerLazySingleton<AuthService>(() => AuthService(sl(), sl(), sl()));
  sl.registerLazySingleton<CategoryService>(
    () => CategoryService(sl<DioClient>()),
  );
  sl.registerLazySingleton<BookService>(() => BookService(sl<DioClient>()));
  sl.registerLazySingleton<BorrowOrderService>(() => BorrowOrderService(sl()));
  sl.registerLazySingleton<FavoriteService>(
    () => FavoriteService(sl<DioClient>()),
  );
  sl.registerLazySingleton<NotificationService>(
    () => NotificationService(sl<DioClient>()),
  );

  // 5. Feature BLoCs (Antigravity registers feature BLoCs here)
  sl.registerFactory<AuthBloc>(() => AuthBloc(sl<AuthService>()));
  sl.registerFactory<BooksBloc>(
    () => BooksBloc(sl<BookService>(), sl<CategoryService>(), sl()),
  );
  sl.registerFactory<CartBloc>(() => CartBloc());
  sl.registerFactory<BorrowingsBloc>(
    () => BorrowingsBloc(sl<BorrowOrderService>()),
  );
  sl.registerFactory<FavoritesBloc>(() => FavoritesBloc(sl<FavoriteService>()));
  sl.registerFactory<NotificationsBloc>(
    () => NotificationsBloc(sl<NotificationService>()),
  );
}
