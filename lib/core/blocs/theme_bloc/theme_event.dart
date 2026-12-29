part of 'theme_bloc.dart';

@immutable
sealed class ThemeEvent {
  const ThemeEvent();
}

final class InitTheme extends ThemeEvent {
  const InitTheme();
}

final class ChangeTheme extends ThemeEvent {
  const ChangeTheme();
}
