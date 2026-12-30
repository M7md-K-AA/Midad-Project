import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_assets.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/di/service_locator.dart';
import 'package:midad_project/core/services/cache_service.dart';
import 'package:midad_project/services/auth_service.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  static const Duration _splashDuration = Duration(seconds: 2);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_splashDuration, _goNext);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _goNext() async {
    if (!mounted) return;
    final hasSeenOnboarding = sl<CacheService>().hasSeenOnboarding;
    if (!hasSeenOnboarding) {
      if (!mounted) return;
      context.pushReplacementNamed(AppRoutes.onboarding);
      return;
    }

    final isLoggedIn = await sl<AuthService>().isLoggedIn();
    if (!mounted) return;
    context.pushReplacementNamed(
      isLoggedIn ? AppRoutes.mainShell : AppRoutes.login,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final footerBorder = context.isDark
        ? colors.outlineVariant
        : colors.secondary.withValues(alpha: 0.40);

    return ParchmentScaffold(
      body: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSizes.pageMargin,
          AppSizes.spacingXL,
          AppSizes.pageMargin,
          AppSizes.spacingS,
        ),
        child: Column(
          children: [
            const SizedBox(height: AppSizes.spacingXL),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 170,
                      height: 170,
                      child: Image.asset(AppAssets.logo, cacheWidth: 512),
                    ),
                    const SizedBox(height: AppSizes.spacingXS),
                    Text(
                      AppStrings.appTagline.tr(),
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacingL),
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsetsDirectional.only(top: AppSizes.spacingM),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: footerBorder, width: 1)),
              ),
              child: Text(
                AppStrings.appVersion.tr(),
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: context.isDark
                      ? colors.secondary
                      : colors.onSecondaryContainer,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
