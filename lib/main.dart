import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/core/blocs/app_bloc_observer.dart';
import 'package:midad_project/blocs/auth_bloc/auth_bloc.dart';
import 'package:midad_project/blocs/blocs.dart';
import 'package:midad_project/core/blocs/theme_bloc/theme_bloc.dart';
import 'package:midad_project/core/constants/app_assets.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/di/service_locator.dart';
import 'package:midad_project/core/routing/app_router.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/theme/app_theme.dart';
import 'package:midad_project/core/network/dio_client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initServiceLocator();

  Bloc.observer = AppBlocObserver();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: AppAssets.translationsPath,
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      child: const MidadApp(),
    ),
  );
}

class MidadApp extends StatelessWidget {
  const MidadApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    sl<DioClient>().setLocale(context.locale.languageCode);
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(
          create: (_) => sl<ThemeBloc>()..add(const InitTheme()),
        ),
        BlocProvider<AuthBloc>(
          create: (_) => sl<AuthBloc>()..add(const CheckAuthStatusEvent()),
        ),
        BlocProvider<BooksBloc>(create: (_) => sl<BooksBloc>()),
        BlocProvider<CartBloc>(create: (_) => sl<CartBloc>()),
        BlocProvider<BorrowingsBloc>(create: (_) => sl<BorrowingsBloc>()),
        BlocProvider<FavoritesBloc>(create: (_) => sl<FavoritesBloc>()),
        BlocProvider<NotificationsBloc>(create: (_) => sl<NotificationsBloc>()),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: AppStrings.appName.tr(),
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            theme: AppTheme.lightTheme(isArabic: isArabic),
            darkTheme: AppTheme.darkTheme(isArabic: isArabic),
            themeMode: themeState.isDark ? ThemeMode.dark : ThemeMode.light,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRouter.onGenerateRoute,
          );
        },
      ),
    );
  }
}
