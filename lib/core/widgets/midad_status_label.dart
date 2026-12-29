import 'package:flutter/material.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_colors.dart';
import 'package:midad_project/core/resources/app_sizes.dart';

enum MidadStatusTone { success, warning, error }

/// Clean, plain status text with a tiny semantic dot (no stamp/pill styling).
class MidadStatusLabel extends StatelessWidget {
  final String label;
  final MidadStatusTone tone;
  final IconData? icon;

  const MidadStatusLabel({
    super.key,
    required this.label,
    this.tone = MidadStatusTone.success,
    this.icon,
  });

  Color _toneColor(BuildContext context) {
    final isDark = context.isDark;
    switch (tone) {
      case MidadStatusTone.success:
        return isDark ? AppColors.darkSuccess : AppColors.lightSuccess;
      case MidadStatusTone.warning:
        return isDark ? AppColors.darkWarning : AppColors.lightWarning;
      case MidadStatusTone.error:
        return isDark ? AppColors.darkError : AppColors.lightError;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _toneColor(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null)
          Icon(icon, size: 14, color: color)
        else
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        const SizedBox(width: AppSizes.spacingXXS),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
