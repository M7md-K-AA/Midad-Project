import 'package:flutter/material.dart';
import 'package:midad_project/core/resources/app_colors.dart';
import 'package:midad_project/core/resources/app_sizes.dart';

enum MidadButtonVariant { primary, secondary, outlined, danger }

class MidadButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final MidadButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final double? width;
  final double height;

  const MidadButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = MidadButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.width,
    this.height = AppSizes.buttonHeight,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveOnPressed = isLoading ? null : onPressed;

    Widget content = isLoading
        ? SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: variant == MidadButtonVariant.outlined
                  ? colors.primary
                  : colors.onPrimary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: AppSizes.spacingXS),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final size = Size(width ?? double.infinity, height);

    if (variant == MidadButtonVariant.outlined) {
      return OutlinedButton(
        onPressed: effectiveOnPressed,
        style: OutlinedButton.styleFrom(minimumSize: size),
        child: content,
      );
    }

    Color bgColor;
    Color fgColor;
    switch (variant) {
      case MidadButtonVariant.primary:
        bgColor = colors.primary;
        fgColor = colors.onPrimary;
        break;
      case MidadButtonVariant.secondary:
        bgColor = colors.secondary;
        fgColor = colors.onSecondary;
        break;
      case MidadButtonVariant.danger:
        bgColor = isDark ? AppColors.darkError : AppColors.lightError;
        fgColor = isDark ? AppColors.darkOnPrimary : AppColors.lightOnPrimary;
        break;
      case MidadButtonVariant.outlined:
        bgColor = Colors.transparent;
        fgColor = colors.onSurface;
        break;
    }

    return ElevatedButton(
      onPressed: effectiveOnPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: fgColor,
        minimumSize: size,
      ),
      child: content,
    );
  }
}
