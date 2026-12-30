import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/manuscript_ornaments.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/midad_status_label.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/book_model.dart';
import 'package:midad_project/models/dummy_data.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class BookDetailsPage extends StatefulWidget {
  final Book? book;
  final bool initialFavorite;
  final ValueChanged<bool>? onFavoriteChanged;
  final VoidCallback? onAddToCart;

  const BookDetailsPage({
    super.key,
    this.book,
    this.initialFavorite = false,
    this.onFavoriteChanged,
    this.onAddToCart,
  });

  @override
  State<BookDetailsPage> createState() => _BookDetailsPageState();
}

class _BookDetailsPageState extends State<BookDetailsPage> {
  late bool _isFavorite;

  Book get _book => widget.book ?? DummyData.alMuqaddimah;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.initialFavorite;
  }

  void _toggleFavorite() {
    setState(() => _isFavorite = !_isFavorite);
    widget.onFavoriteChanged?.call(_isFavorite);
    MidadSnackBar.showSuccess(
      context,
      _isFavorite
          ? AppStrings.addedToFavorites.tr()
          : AppStrings.removedFromFavorites.tr(),
    );
  }

  void _addToCart() {
    widget.onAddToCart?.call();
    MidadSnackBar.showSuccess(context, AppStrings.addedToCart.tr());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final book = _book;

    return ParchmentScaffold(
      body: Column(
        children: [
          MidadPageHeader(
            title: AppStrings.bookDetails.tr(),
            leading: MidadBackButton(),
            trailing: MidadCircleIconButton(
              icon: _isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              tooltip: AppStrings.favorites.tr(),
              onPressed: _toggleFavorite,
            ),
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Hero card frame with manuscript corner ornaments
                  ManuscriptCornerFrame(
                    size: 22,
                    opacity: 0.28,
                    inset: AppSizes.spacingXS,
                    child: Container(width: double.infinity,
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSizes.spacingL,
                        AppSizes.spacingL,
                        AppSizes.spacingL,
                        AppSizes.spacingM,
                      ),
                      decoration: AppDecorations.manuscriptHeroFrame(context),
                      child: Column(
                        children: [
                          Container(
                            width: 150,
                            height: 200,
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHigh,
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusS),
                              border: Border.all(
                                color: context.isDark
                                    ? colors.outlineVariant
                                    : colors.secondary
                                        .withValues(alpha: 0.40),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: book.coverUrl != null &&
                                    book.coverUrl!.isNotEmpty
                                ? Image.network(
                                    book.coverUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Icon(
                                      Icons.menu_book_rounded,
                                      size: 48,
                                      color: colors.onSurfaceVariant,
                                    ),
                                  )
                                : Icon(
                                    Icons.menu_book_rounded,
                                    size: 48,
                                    color: colors.onSurfaceVariant,
                                  ),
                          ),
                          const SizedBox(height: AppSizes.spacingM),
                          Text(
                            book.title,
                            textAlign: TextAlign.center,
                            style: textTheme.headlineMedium,
                          ),
                          if (book.originalTitle != null) ...[
                            const SizedBox(height: AppSizes.spacingXXS),
                            Text(
                              book.originalTitle!,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyLarge,
                            ),
                          ],
                          const SizedBox(height: AppSizes.spacingXXS),
                          Text(
                            '${book.author} \u2022 '
                            '${AppStrings.editionYear.tr(args: ['${book.editionYear}'])}',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSizes.spacingS),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSizes.spacingM,
                            runSpacing: AppSizes.spacingXS,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: 18,
                                    color: colors.secondary,
                                  ),
                                  const SizedBox(width: AppSizes.spacingXXS),
                                  Text(
                                    '${book.rating.toStringAsFixed(1)} '
                                    '(${book.ratingsCount})',
                                    style: textTheme.labelLarge?.copyWith(
                                      color: colors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                              MidadStatusLabel(
                                label: book.isAvailable
                                    ? AppStrings.availableCopies.tr(
                                        args: ['${book.copiesAvailable}'],
                                      )
                                    : AppStrings.unavailable.tr(),
                                tone: book.isAvailable
                                    ? MidadStatusTone.success
                                    : MidadStatusTone.error,
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.sell_outlined,
                                    size: 18,
                                    color: colors.secondary,
                                  ),
                                  const SizedBox(width: AppSizes.spacingXXS),
                                  Text(
                                    '${AppStrings.price.tr()}: '
                                    '\$${book.price.toStringAsFixed(2)}',
                                    style: textTheme.labelLarge?.copyWith(
                                      color: colors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingL),

                  // Info tiles
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _InfoTile(
                            label: AppStrings.shelf.tr(),
                            value: book.shelf,
                            icon: Icons.shelves,
                          ),
                        ),
                        const SizedBox(width: AppSizes.spacingXS),
                        Expanded(
                          child: _InfoTile(
                            label: AppStrings.loanPeriod.tr(),
                            value: AppStrings.daysCount.tr(
                              args: ['${book.loanDays}'],
                            ),
                            icon: Icons.calendar_month_outlined,
                          ),
                        ),
                        const SizedBox(width: AppSizes.spacingXS),
                        Expanded(
                          child: _InfoTile(
                            label: AppStrings.languageLabel.tr(),
                            value: book.language,
                            icon: Icons.translate_rounded,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingL),

                  // Synopsis
                  SectionHeader(title: AppStrings.synopsis.tr()),
                  const SizedBox(height: AppSizes.spacingXS),
                  Container(
                    padding: const EdgeInsets.all(AppSizes.spacingM),
                    decoration: AppDecorations.manuscriptCard(context),
                    child: Text(
                      book.synopsis,
                      style: textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom actions
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSizes.pagePadding,
              AppSizes.spacingS,
              AppSizes.pagePadding,
              AppSizes.spacingM,
            ),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: context.isDark
                      ? colors.outlineVariant
                      : colors.secondary.withValues(alpha: 0.40),
                ),
              ),
            ),
            child: MidadButton(
              label: AppStrings.addToCart.tr(),
              icon: Icons.shopping_bag_outlined,
              variant: MidadButtonVariant.primary,
              onPressed: book.isAvailable ? _addToCart : null,
            ),
          ),
        ],
      ),
    );
  }

}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spacingXS,
        vertical: AppSizes.spacingS,
      ),
      decoration: AppDecorations.manuscriptCard(context),
      child: Column(
        children: [
          Icon(icon, size: 18, color: colors.secondary),
          const SizedBox(height: AppSizes.spacingXXS),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}
