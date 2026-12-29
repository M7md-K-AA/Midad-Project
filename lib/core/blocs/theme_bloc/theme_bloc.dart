import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:midad_project/core/services/cache_service.dart';

part 'theme_event.dart';
part 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final CacheService _cacheService;

  ThemeBloc(this._cacheService) : super(const LightTheme()) {
    on<InitTheme>((event, emit) {
      final isDark = _cacheService.isDarkTheme;
      emit(isDark ? const DarkTheme() : const LightTheme());
    });

    on<ChangeTheme>((event, emit) async {
      final isCurrentlyDark = _cacheService.isDarkTheme;
      final nextIsDark = !isCurrentlyDark;
      emit(nextIsDark ? const DarkTheme() : const LightTheme());
      await _cacheService.setDarkTheme(nextIsDark);
    });
  }
}
