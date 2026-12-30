import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/core/di/service_locator.dart';
import 'package:midad_project/core/network/dio_client.dart';
import 'package:midad_project/core/blocs/theme_bloc/theme_bloc.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class SettingsPage extends StatelessWidget {
  /// Optional BLoC-ready hooks. When null, the page uses [ThemeBloc]
  /// and `EasyLocalization` from the app root.
  final ValueChanged<bool>? onDarkModeChanged;
  final ValueChanged<Locale>? onLanguageChanged;

  const SettingsPage({
    super.key,
    this.onDarkModeChanged,
    this.onLanguageChanged,
  });

  Future<void> _changeLanguage(
    BuildContext context,
    String languageCode,
  ) async {
    if (context.locale.languageCode == languageCode) return;
    final locale = Locale(languageCode);
    sl<DioClient>().setLocale(languageCode);
    await context.setLocale(locale);
    if (!context.mounted) return;
    final onLanguageChanged = this.onLanguageChanged;
    if (onLanguageChanged != null) {
      onLanguageChanged(locale);
    }
  }

  void _toggleDarkMode(BuildContext context, bool isDarkNow) {
    final onDarkModeChanged = this.onDarkModeChanged;
    if (onDarkModeChanged != null) {
      onDarkModeChanged(!isDarkNow);
    } else {
      context.read<ThemeBloc>().add(const ChangeTheme());
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final languageCode = context.locale.languageCode;

    return ParchmentScaffold(
      body: Column(
        children: [
          MidadPageHeader(
            title: AppStrings.settings.tr(),
            leading: MidadBackButton(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSizes.pagePadding,
                AppSizes.spacingXS,
                AppSizes.pagePadding,
                AppSizes.spacingL,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.preferences.tr(),
                    style: textTheme.labelLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingXS),
                  Container(
                    decoration: AppDecorations.manuscriptCard(context),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        // Language row
                        Padding(
                          padding: const EdgeInsets.all(AppSizes.spacingM),
                          child: Row(
                            children: [
                              Icon(
                                Icons.translate_rounded,
                                size: 22,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: AppSizes.spacingS),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppStrings.language.tr(),
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${AppStrings.english.tr()} (LTR) / '
                                      '${AppStrings.arabic.tr()} (RTL)',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSizes.spacingXS),
                              _LanguagePill(
                                label: AppStrings.languageEnglishShort.tr(),
                                selected: languageCode == 'en',
                                onTap: () async =>
                                    _changeLanguage(context, 'en'),
                              ),
                              const SizedBox(width: AppSizes.spacingXS),
                              _LanguagePill(
                                label: AppStrings.languageArabicShort.tr(),
                                selected: languageCode == 'ar',
                                onTap: () async =>
                                    _changeLanguage(context, 'ar'),
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: colors.outlineVariant.withValues(alpha: 0.5),
                        ),
                        // Dark mode row
                        BlocBuilder<ThemeBloc, ThemeState>(
                          builder: (context, themeState) {
                            return Padding(
                              padding: const EdgeInsets.all(AppSizes.spacingM),
                              child: Row(
                                children: [
                                  Icon(
                                    themeState.isDark
                                        ? Icons.dark_mode_outlined
                                        : Icons.light_mode_outlined,
                                    size: 22,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: AppSizes.spacingS),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppStrings.darkMode.tr(),
                                          style: textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          AppStrings.darkModeSubtitle.tr(),
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch(
                                    value: themeState.isDark,
                                    onChanged: (_) => _toggleDarkMode(
                                      context,
                                      themeState.isDark,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingL),
                  Text(
                    AppStrings.security.tr(),
                    style: textTheme.labelLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingXS),
                  Container(
                    decoration: AppDecorations.manuscriptCard(context),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.pushNamed(AppRoutes.changePassword),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.spacingM),
                        child: Row(
                          children: [
                            Icon(
                              Icons.key_outlined,
                              size: 22,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppSizes.spacingS),
                            Expanded(
                              child: Text(
                                AppStrings.changePassword.tr(),
                                style: textTheme.titleMedium,
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 22,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LanguagePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Material(
      color: selected ? colors.primary : colors.surfaceContainer,
      shape: StadiumBorder(
        side: selected
            ? BorderSide.none
            : BorderSide(
                color: context.isDark
                    ? colors.outlineVariant
                    : colors.secondary.withValues(alpha: 0.40),
              ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacingS,
            vertical: AppSizes.spacingXXS + 2,
          ),
          child: Text(
            label,
            style: textTheme.labelLarge?.copyWith(
              color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
