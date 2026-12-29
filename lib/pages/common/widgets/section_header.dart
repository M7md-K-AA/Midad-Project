import 'package:flutter/material.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';

/// Section title with an optional trailing action (e.g. "View All").
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: textTheme.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: colors.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spacingXS,
                vertical: AppSizes.spacingXXS,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel!,
                  style: textTheme.labelLarge?.copyWith(color: colors.primary),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: colors.primary,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Simple page header: circular back button, centered title, optional trailing widget.
class MidadPageHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Widget? leading;
  final VoidCallback? onBack;

  const MidadPageHeader({
    super.key,
    required this.title,
    this.trailing,
    this.leading,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSizes.pagePadding,
        AppSizes.spacingM,
        AppSizes.pagePadding,
        AppSizes.spacingS,
      ),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: leading,
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleLarge,
            ),
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: trailing ?? const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular icon button that matches the manuscript design.
class MidadCircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;

  const MidadCircleIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
  });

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
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            size: 20,
            color: colors.onSurface,
            semanticLabel: tooltip,
          ),
        ),
      ),
    );
  }
}
