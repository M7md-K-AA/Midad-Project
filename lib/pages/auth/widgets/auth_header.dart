import 'package:flutter/material.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/widgets/manuscript_ornaments.dart';

/// Circular manuscript-styled back button used on auth screens.
class MidadBackButton extends StatelessWidget {
  final VoidCallback? onBack;

  const MidadBackButton({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final borderColor = context.isDark
        ? colors.outlineVariant
        : colors.secondary.withValues(alpha: 0.40);

    return Material(
      color: colors.surfaceContainer,
      shape: CircleBorder(side: BorderSide(color: borderColor, width: 1)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onBack ?? () => Navigator.of(context).maybePop(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            Icons.arrow_back,
            size: 20,
            color: colors.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Shared header for auth screens.
/// Supports an optional brand label, an optional square icon badge,
/// a back button, a headline title and a supporting subtitle.
class AuthHeader extends StatelessWidget {
  final String? brandLabel;
  final String title;
  final String subtitle;
  final IconData? icon;
  final bool showBackButton;
  final VoidCallback? onBack;

  const AuthHeader({
    super.key,
    this.brandLabel,
    required this.title,
    required this.subtitle,
    this.icon,
    this.showBackButton = false,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final borderColor = context.isDark
        ? colors.outlineVariant
        : colors.secondary.withValues(alpha: 0.40);

    return Stack(
      children: [
        PositionedDirectional(
          top: 0,
          end: 0,
          child: IgnorePointer(
            child: ManuscriptOrnament(
              size: 32,
              opacity: context.isDark ? 0.34 : 0.30,
            ),
          ),
        ),
        Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showBackButton) ...[
          MidadBackButton(onBack: onBack),
          const SizedBox(height: AppSizes.spacingM),
        ],
        if (brandLabel != null) ...[
          Text(
            brandLabel!,
            style: textTheme.titleLarge?.copyWith(color: colors.primary),
          ),
          const SizedBox(height: AppSizes.spacingXS),
        ],
        if (icon != null) ...[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppSizes.radiusS),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: Icon(icon, size: 22, color: colors.onSurface),
          ),
          const SizedBox(height: AppSizes.spacingM),
        ],
        Text(title, style: textTheme.headlineMedium),
        const SizedBox(height: AppSizes.spacingXS),
        Text(subtitle, style: textTheme.bodyMedium),
      ],
    ),
      ],
    );
  }
}

/// Bottom "New here? Action" / "Already registered? Sign in" link row.
class AuthFooterLink extends StatelessWidget {
  final String text;
  final String actionText;
  final VoidCallback onTap;

  const AuthFooterLink({
    super.key,
    required this.text,
    required this.actionText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final dividerColor = context.isDark
        ? colors.outlineVariant
        : colors.secondary.withValues(alpha: 0.40);

    return Container(
      padding: const EdgeInsets.only(top: AppSizes.spacingM),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: dividerColor, width: 1),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSizes.spacingXXS,
        children: [
          Text(text, style: textTheme.bodyMedium),
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spacingXS,
                vertical: AppSizes.spacingXXS,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: colors.primary,
            ),
            child: Text(
              actionText,
              style: textTheme.labelLarge?.copyWith(color: colors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
