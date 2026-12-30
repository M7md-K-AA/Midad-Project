import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/blocs/blocs.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/book_card.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/models.dart';

class CartPage extends StatefulWidget {
  /// When true, the page runs inside [MainShellPage] and skips its own
  /// safe area and paper texture to avoid nesting duplicates.
  final bool embedded;

  const CartPage({super.key, this.embedded = false});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  void _remove(int bookId) {
    context.read<CartBloc>().add(RemoveBookFromCart(bookId));
    MidadSnackBar.showSuccess(context, AppStrings.removedFromCart.tr());
  }

  void _confirmAll(List<BookModel> books) {
    context.pushNamed(AppRoutes.bookBooking, arguments: books);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cartState) {
        final books = cartState.items;
        return ParchmentScaffold(
          safeArea: !widget.embedded,
          usePaperTexture: !widget.embedded,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSizes.pagePadding,
                  AppSizes.spacingL,
                  AppSizes.pagePadding,
                  AppSizes.spacingM,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.cartTitle.tr(),
                        style: textTheme.headlineMedium,
                      ),
                    ),
                    if (books.isNotEmpty)
                      Text(
                        AppStrings.volumesCount.tr(args: ['${books.length}']),
                        style: textTheme.labelLarge?.copyWith(
                          color: context.isDark
                              ? colors.secondary
                              : colors.onSecondaryContainer,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: books.isEmpty
                    ? MidadEmptyWidget(
                        icon: Icons.shopping_bag_outlined,
                        title: AppStrings.cartEmpty.tr(),
                        actionLabel: AppStrings.allBooks.tr(),
                        onAction: () => context.pushNamed(AppRoutes.search),
                      )
                    : ListView.separated(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          AppSizes.pagePadding,
                          AppSizes.spacingXS,
                          AppSizes.pagePadding,
                          AppSizes.spacingL,
                        ),
                        itemCount: books.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSizes.spacingS),
                        itemBuilder: (context, index) {
                          final book = books[index];
                          return Row(
                            children: [
                              Expanded(
                                child: BookCard(
                                  title: book.name,
                                  author: book.author,
                                  coverUrl: null,
                                  shelf: null,
                                  isAvailable: book.isAvailable,
                                  isHorizontal: true,
                                  onTap: () => context.pushNamed(
                                    AppRoutes.bookDetails,
                                    arguments: book,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSizes.spacingXXS),
                              IconButton(
                                onPressed: () => _remove(book.id),
                                tooltip: AppStrings.delete.tr(),
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: colors.error,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              if (books.isNotEmpty)
                Container(
                  margin: const EdgeInsetsDirectional.fromSTEB(
                    AppSizes.pagePadding,
                    0,
                    AppSizes.pagePadding,
                    AppSizes.spacingM,
                  ),
                  padding: const EdgeInsets.all(AppSizes.spacingM),
                  decoration: AppDecorations.elevatedSurface(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppStrings.totalQueued.tr(),
                              style: textTheme.bodyMedium,
                            ),
                          ),
                          Text(
                            AppStrings.booksCount.tr(args: ['${books.length}']),
                            style: textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.spacingS),
                      MidadButton(
                        label: AppStrings.confirmAllBookings.tr(),
                        icon: Icons.check_circle_outline_rounded,
                        onPressed: () => _confirmAll(books),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
