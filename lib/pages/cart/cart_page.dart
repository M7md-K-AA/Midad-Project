import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/book_card.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/book_model.dart';
import 'package:midad_project/models/dummy_data.dart';

class CartPage extends StatefulWidget {
  final List<Book>? books;
  final ValueChanged<Book>? onRemove;
  final ValueChanged<List<Book>>? onConfirmAll;

  /// When true, the page runs inside [MainShellPage] and skips its own
  /// safe area and paper texture to avoid nesting duplicates.
  final bool embedded;

  const CartPage({
    super.key,
    this.books,
    this.onRemove,
    this.onConfirmAll,
    this.embedded = false,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late List<Book> _books;

  @override
  void initState() {
    super.initState();
    _books = List<Book>.from(widget.books ?? DummyData.cartBooks);
  }

  void _remove(Book book) {
    setState(() => _books.remove(book));
    widget.onRemove?.call(book);
    MidadSnackBar.showSuccess(context, AppStrings.removedFromCart.tr());
  }

  void _confirmAll() {
    final onConfirmAll = widget.onConfirmAll;
    if (onConfirmAll != null) {
      onConfirmAll(_books);
    } else {
      context.pushNamed(AppRoutes.bookBooking, arguments: _books);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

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
                if (_books.isNotEmpty)
                  Text(
                    AppStrings.volumesCount.tr(args: ['${_books.length}']),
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
            child: _books.isEmpty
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
                    itemCount: _books.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSizes.spacingS),
                    itemBuilder: (context, index) {
                      final book = _books[index];
                      return Row(
                        children: [
                          Expanded(
                            child: BookCard(
                              title: book.title,
                              author: book.author,
                              coverUrl: book.coverUrl,
                              shelf: book.shelf,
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
                            onPressed: () => _remove(book),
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
          if (_books.isNotEmpty)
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
                        AppStrings.booksCount.tr(args: ['${_books.length}']),
                        style: textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.spacingS),
                  MidadButton(
                    label: AppStrings.confirmAllBookings.tr(),
                    icon: Icons.check_circle_outline_rounded,
                    onPressed: _confirmAll,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
