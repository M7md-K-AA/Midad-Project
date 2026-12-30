import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/blocs/blocs.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/manuscript_ornaments.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/midad_status_label.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class BookDetailsPage extends StatelessWidget {
  final BookModel? book;

  const BookDetailsPage({super.key, this.book});

  void _addToCart(BuildContext context, BookModel book) {
    context.read<CartBloc>().add(AddBookToCart(book));
    MidadSnackBar.showSuccess(context, AppStrings.addedToCart.tr());
  }

  void _borrowNow(BuildContext context, BookModel book) {
    context.pushNamed(AppRoutes.bookBooking, arguments: [book]);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final selectedBook = book;
    if (selectedBook == null) {
      return ParchmentScaffold(
        body: MidadErrorWidget(message: AppStrings.noData.tr()),
      );
    }

    return ParchmentScaffold(
      body: Column(
        children: [
          MidadPageHeader(
            title: AppStrings.bookDetails.tr(),
            leading: MidadBackButton(),
            trailing: BlocBuilder<FavoritesBloc, FavoritesState>(
              builder: (context, favorites) {
                final isFavorite = favorites.favoriteIds.contains(
                  selectedBook.id,
                );
                return MidadCircleIconButton(
                  icon: isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  tooltip: AppStrings.favorites.tr(),
                  onPressed: () => context.read<FavoritesBloc>().add(
                    ToggleFavoriteEvent(selectedBook),
                  ),
                );
              },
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
                  ManuscriptCornerFrame(
                    size: 22,
                    opacity: 0.28,
                    inset: AppSizes.spacingXS,
                    child: Container(
                      width: double.infinity,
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
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusS,
                              ),
                              border: Border.all(
                                color: context.isDark
                                    ? colors.outlineVariant
                                    : colors.secondary.withValues(alpha: 0.40),
                              ),
                            ),
                            child: Icon(
                              Icons.menu_book_rounded,
                              size: 48,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSizes.spacingM),
                          Text(
                            selectedBook.name,
                            textAlign: TextAlign.center,
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSizes.spacingXXS),
                          Text(
                            selectedBook.author,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium,
                          ),
                          if (selectedBook.category != null) ...[
                            const SizedBox(height: AppSizes.spacingXXS),
                            Text(
                              selectedBook.category!.name,
                              textAlign: TextAlign.center,
                              style: textTheme.bodySmall,
                            ),
                          ],
                          const SizedBox(height: AppSizes.spacingS),
                          MidadStatusLabel(
                            label: selectedBook.isAvailable
                                ? AppStrings.availableCopies.tr(
                                    args: ['${selectedBook.quantity}'],
                                  )
                                : AppStrings.unavailable.tr(),
                            tone: selectedBook.isAvailable
                                ? MidadStatusTone.success
                                : MidadStatusTone.error,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingL),
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(
                          child: _InfoTile(
                            label: AppStrings.categories.tr(),
                            value:
                                selectedBook.category?.name ??
                                AppStrings.noData.tr(),
                            icon: Icons.category_outlined,
                          ),
                        ),
                        const SizedBox(width: AppSizes.spacingXS),
                        Expanded(
                          child: _InfoTile(
                            label: AppStrings.copiesAvailable.tr(),
                            value: '${selectedBook.quantity}',
                            icon: Icons.inventory_2_outlined,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingL),
                  SectionHeader(title: AppStrings.synopsis.tr()),
                  const SizedBox(height: AppSizes.spacingXS),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSizes.spacingM),
                    decoration: AppDecorations.manuscriptCard(context),
                    child: Text(
                      selectedBook.description ?? AppStrings.noData.tr(),
                      style: textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
            child: Row(
              children: [
                Expanded(
                  child: MidadButton(
                    label: AppStrings.addToCart.tr(),
                    icon: Icons.shopping_bag_outlined,
                    variant: MidadButtonVariant.outlined,
                    onPressed: selectedBook.isAvailable
                        ? () => _addToCart(context, selectedBook)
                        : null,
                  ),
                ),
                const SizedBox(width: AppSizes.spacingS),
                Expanded(
                  child: MidadButton(
                    label: AppStrings.borrowNow.tr(),
                    icon: Icons.menu_book_rounded,
                    onPressed: selectedBook.isAvailable
                        ? () => _borrowNow(context, selectedBook)
                        : null,
                  ),
                ),
              ],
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
