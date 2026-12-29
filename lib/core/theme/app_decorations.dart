import 'package:flutter/material.dart';
import 'package:midad_project/core/resources/app_colors.dart';
import 'package:midad_project/core/resources/app_sizes.dart';

/// Reusable manuscript & tonal surface decorations.
/// Light Mode: Aged paper surfaces with delicate Antique Brass hairline borders.
/// Dark Mode: Tonal espresso stepping with 1px warm bronze hairline borders (NO drop shadows).
class AppDecorations {
  AppDecorations._();

  /// Primary card container (Level 1 surface).
  static BoxDecoration manuscriptCard(
    BuildContext context, {
    double radius = AppSizes.radiusS,
    Color? backgroundColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: backgroundColor ??
          (isDark
              ? AppColors.darkSurfaceContainerLow
              : AppColors.lightSurfaceContainerLow),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isDark
            ? AppColors.darkOutlineVariant
            : AppColors.lightSecondary.withValues(alpha: 0.40),
        width: 1.0,
      ),
    );
  }

  /// Elevated container (Level 2 surface: inputs, modals, bottom sheets, summary boxes).
  static BoxDecoration elevatedSurface(
    BuildContext context, {
    double radius = AppSizes.radiusM,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark
          ? AppColors.darkSurfaceContainerHigh
          : AppColors.lightSurfaceContainerHigh,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isDark
            ? AppColors.darkOutlineVariant
            : AppColors.lightSecondary.withValues(alpha: 0.45),
        width: 1.0,
      ),
    );
  }

  /// Ornate double-border manuscript frame for featured hero boxes (e.g., BookDetails hero).
  static BoxDecoration manuscriptHeroFrame(
    BuildContext context, {
    double radius = AppSizes.radiusM,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark
          ? AppColors.darkSurfaceContainerLow
          : AppColors.lightSurfaceContainerLow,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isDark
            ? AppColors.darkPrimary.withValues(alpha: 0.35)
            : AppColors.lightSecondary.withValues(alpha: 0.55),
        width: 1.25,
      ),
    );
  }
}
