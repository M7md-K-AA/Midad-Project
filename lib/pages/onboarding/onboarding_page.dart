import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/di/service_locator.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/responsive_helper.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/manuscript_ornaments.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/core/services/cache_service.dart';

class OnboardingPage extends StatefulWidget {
  /// Called when the user skips or completes onboarding.
  /// When null, the page navigates to [AppRoutes.login].
  final VoidCallback? onFinished;

  const OnboardingPage({super.key, this.onFinished});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingItem {
  final String titleKey;
  final String descriptionKey;
  final IconData icon;

  const _OnboardingItem({
    required this.titleKey,
    required this.descriptionKey,
    required this.icon,
  });
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const List<_OnboardingItem> _items = [
    _OnboardingItem(
      titleKey: AppStrings.onboardingTitle1,
      descriptionKey: AppStrings.onboardingDesc1,
      icon: Icons.auto_stories_outlined,
    ),
    _OnboardingItem(
      titleKey: AppStrings.onboardingTitle2,
      descriptionKey: AppStrings.onboardingDesc2,
      icon: Icons.library_add_outlined,
    ),
    _OnboardingItem(
      titleKey: AppStrings.onboardingTitle3,
      descriptionKey: AppStrings.onboardingDesc3,
      icon: Icons.notifications_active_outlined,
    ),
  ];

  bool get _isLastPage => _currentIndex == _items.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await sl<CacheService>().setHasSeenOnboarding(true);
    if (!mounted) return;

    final onFinished = widget.onFinished;
    if (onFinished != null) {
      onFinished();
    } else {
      context.pushReplacementNamed(AppRoutes.login);
    }
  }

  void _next() {
    if (_isLastPage) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_currentIndex == 0) return;
    _pageController.previousPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return ParchmentScaffold(
      body: ResponsiveHelper.constrainForm(
        maxWidth: 520,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            20,
            AppSizes.spacingL,
            20,
            AppSizes.spacingL,
          ),
          child: Column(
            children: [
              // Header: back button (pages 2-3) or brand (page 1), plus Skip.
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _currentIndex == 0
                          ? Text(
                              AppStrings.appName.tr(),
                              style: textTheme.titleMedium?.copyWith(
                                color: colors.primary,
                              ),
                            )
                          : MidadBackButton(onBack: _back),
                    ),
                  ),
                  TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.onSurfaceVariant,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spacingS,
                        vertical: AppSizes.spacingXS,
                      ),
                    ),
                    child: Text(
                      AppStrings.skip.tr(),
                      style: textTheme.labelLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _items.length,
                  onPageChanged: (index) =>
                      setState(() => _currentIndex = index),
                  itemBuilder: (context, index) =>
                      _OnboardingSlide(item: _items[index]),
                ),
              ),
              Row(
                children: [
                  Expanded(child: _StepIndicator(current: _currentIndex)),
                  MidadButton(
                    label: _isLastPage
                        ? AppStrings.getStarted.tr()
                        : AppStrings.next.tr(),
                    onPressed: _next,
                    width: 132,
                    height: 48,
                    icon: _isLastPage ? Icons.check : Icons.arrow_forward,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  final _OnboardingItem item;

  const _OnboardingSlide({required this.item});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.spacingL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: ManuscriptCornerFrame(
                size: 26,
                opacity: 0.30,
                inset: AppSizes.spacingS,
                child: Container(
                  decoration: AppDecorations.manuscriptHeroFrame(
                    context,
                    radius: AppSizes.radiusM,
                  ),
                  child: Center(
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.secondary.withValues(
                          alpha: context.isDark ? 0.14 : 0.10,
                        ),
                        border: Border.all(
                          color: colors.secondary.withValues(alpha: 0.45),
                          width: 1,
                        ),
                      ),
                      child: Icon(item.icon, size: 52, color: colors.secondary),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spacingL),
          Text(
            item.titleKey.tr(),
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSizes.spacingXS),
          Text(
            item.descriptionKey.tr(),
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int current;

  const _StepIndicator({required this.current});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        for (var i = 0; i < _OnboardingPageState._items.length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsetsDirectional.only(end: AppSizes.spacingXS),
            width: i == current ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == current
                  ? colors.primary
                  : colors.secondary.withValues(alpha: 0.40),
              borderRadius: BorderRadius.circular(AppSizes.radiusPill),
            ),
          ),
      ],
    );
  }
}
