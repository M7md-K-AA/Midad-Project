part of 'theme_bloc.dart';

@immutable
sealed class ThemeState {
  const ThemeState();

  bool get isDark => this is DarkTheme;
}

final class LightTheme extends ThemeState {
  const LightTheme();
}

final class DarkTheme extends ThemeState {
  const DarkTheme();
}
