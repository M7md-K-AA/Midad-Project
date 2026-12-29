import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/responsive_helper.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/widgets/book_card.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/book_model.dart';
import 'package:midad_project/models/dummy_data.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class FavoritesPage extends StatefulWidget {
  final List<Book>? books;
  final ValueChanged<Book>? onRemove;
  final ValueChanged<Book>? onBookTap;

  const FavoritesPage({
    super.key,
    this.books,
    this.onRemove,
    this.onBookTap,
  });

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late List<Book> _books;

  @override
  void initState() {
    super.initState();
    _books = List<Book>.from(
      widget.books ?? const [DummyData.alMuqaddimah, DummyData.kitabAlManazir],
    );
  }

  void _remove(Book book) {
    setState(() => _books.remove(book));
    widget.onRemove?.call(book);
    MidadSnackBar.showSuccess(context, AppStrings.removedFromFavorites.tr());
  }

  void _openBook(Book book) {
    final onBookTap = widget.onBookTap;
    if (onBookTap != null) {
      onBookTap(book);
    } else {
      context.pushNamed(AppRoutes.bookDetails, arguments: book);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ParchmentScaffold(
      body: Column(
        children: [
          MidadPageHeader(
            title: AppStrings.favorites.tr(),
            leading: MidadBackButton(),
          ),
          Expanded(
            child: _books.isEmpty
                ? MidadEmptyWidget(
                    icon: Icons.favorite_border_rounded,
                    title: AppStrings.noFavorites.tr(),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSizes.pagePadding,
                      AppSizes.spacingXS,
                      AppSizes.pagePadding,
                      AppSizes.spacingL,
                    ),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _books.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                            ResponsiveHelper.gridCrossAxisCount(context),
                        crossAxisSpacing: AppSizes.spacingM,
                        mainAxisSpacing: AppSizes.spacingM,
                        childAspectRatio:
                            ResponsiveHelper.bookGridAspectRatio(context),
                      ),
                      itemBuilder: (context, index) {
                        final book = _books[index];
                        return FittedBox(
                          fit: BoxFit.contain,
                          child: BookCard(
                            title: book.title,
                            author: book.author,
                            coverUrl: book.coverUrl,
                            rating: book.rating,
                            isAvailable: book.isAvailable,
                            isFavorite: true,
                            onTap: () => _openBook(book),
                            onFavoriteTap: () => _remove(book),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
