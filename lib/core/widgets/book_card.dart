import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/midad_status_label.dart';

/// Reusable Book Card for Home carousels, ViewAll grids, Search results, and Favorites.
class BookCard extends StatelessWidget {
  final String title;
  final String author;
  final String? coverUrl;
  final double? rating;
  final String? shelf;
  final bool isAvailable;
  final bool isFavorite;
  final bool isHorizontal;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;

  const BookCard({
    super.key,
    required this.title,
    required this.author,
    this.coverUrl,
    this.rating,
    this.shelf,
    this.isAvailable = true,
    this.isFavorite = false,
    this.isHorizontal = false,
    this.onTap,
    this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusS),
      child: Container(
        width: isHorizontal ? double.infinity : AppSizes.bookCardWidth,
        padding: const EdgeInsets.all(AppSizes.spacingS),
        decoration: AppDecorations.manuscriptCard(context),
        child: isHorizontal ? _buildHorizontal(context) : _buildVertical(context),
      ),
    );
  }

  Widget _buildCover(BuildContext context, {required double width, required double height}) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusXS),
      child: Container(
        width: width,
        height: height,
        color: colors.surfaceContainerHigh,
        child: coverUrl != null && coverUrl!.isNotEmpty
            ? Image.network(
                coverUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Icon(
                  Icons.menu_book_rounded,
                  color: colors.onSurfaceVariant,
                  size: 32,
                ),
              )
            : Icon(
                Icons.menu_book_rounded,
                color: colors.onSurfaceVariant,
                size: 32,
              ),
      ),
    );
  }

  Widget _buildStatusLabel(BuildContext context) {
    return MidadStatusLabel(
      label: isAvailable
          ? AppStrings.available.tr()
          : AppStrings.unavailable.tr(),
      tone: isAvailable
          ? MidadStatusTone.success
          : MidadStatusTone.error,
    );
  }

  Widget _buildVertical(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          children: [
            _buildCover(
              context,
              width: double.infinity,
              height: AppSizes.bookCoverHeight,
            ),
            if (onFavoriteTap != null)
              PositionedDirectional(
                top: 6,
                end: 6,
                child: InkWell(
                  onTap: onFavoriteTap,
                  borderRadius: BorderRadius.circular(AppSizes.radiusPill),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor:
                        Theme.of(context).colorScheme.surface.withValues(alpha: 0.85),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: isFavorite
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSizes.spacingXS),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleSmall,
        ),
        const SizedBox(height: 2),
        Text(
          author,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: AppSizes.spacingXS),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (rating != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    rating!.toStringAsFixed(1),
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.star_rounded,
                    size: 14,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ],
              ),
            _buildStatusLabel(context),
          ],
        ),
      ],
    );
  }

  Widget _buildHorizontal(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        _buildCover(
          context,
          width: AppSizes.bookThumbWidth,
          height: AppSizes.bookThumbHeight,
        ),
        const SizedBox(width: AppSizes.spacingS),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall,
              ),
              const SizedBox(height: 2),
              Text(
                author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSizes.spacingXS),
              Row(
                children: [
                  if (rating != null) ...[
                    Text(
                      rating!.toStringAsFixed(1),
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    const SizedBox(width: AppSizes.spacingXS),
                  ],
                  if (shelf != null) ...[
                    Flexible(
                      child: Text(
                        '${AppStrings.shelf.tr()}: $shelf',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                    ),
                    const Spacer(),
                  ],
                  _buildStatusLabel(context),
                ],
              ),
            ],
          ),
        ),
        if (onFavoriteTap != null)
          IconButton(
            onPressed: onFavoriteTap,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
