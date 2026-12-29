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

class ViewAllBooksPage extends StatefulWidget {
  final String? title;
  final List<Book>? books;
  final ValueChanged<Book>? onBookTap;
  final VoidCallback? onFilterTap;

  const ViewAllBooksPage({
    super.key,
    this.title,
    this.books,
    this.onBookTap,
    this.onFilterTap,
  });

  @override
  State<ViewAllBooksPage> createState() => _ViewAllBooksPageState();
}

class _ViewAllBooksPageState extends State<ViewAllBooksPage> {
  final Set<String> _favoriteIds = {};

  List<Book> get _books => widget.books ?? DummyData.allBooks;

  void _openBook(Book book) {
    final onBookTap = widget.onBookTap;
    if (onBookTap != null) {
      onBookTap(book);
    } else {
      context.pushNamed(AppRoutes.bookDetails, arguments: book);
    }
  }

  void _openFilter() {
    final onFilterTap = widget.onFilterTap;
    if (onFilterTap != null) {
      onFilterTap();
    } else {
      context.pushNamed(AppRoutes.search);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final books = _books;

    return ParchmentScaffold(
      body: Column(
        children: [
          MidadPageHeader(
            title: widget.title ?? AppStrings.featuredBooks.tr(),
            leading: MidadBackButton(),
            trailing: MidadCircleIconButton(
              icon: Icons.tune_rounded,
              tooltip: AppStrings.filter.tr(),
              onPressed: _openFilter,
            ),
          ),
          Expanded(
            child: books.isEmpty
                ? MidadEmptyWidget(
                    icon: Icons.menu_book_outlined,
                    title: AppStrings.noData.tr(),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSizes.pagePadding,
                      AppSizes.spacingXS,
                      AppSizes.pagePadding,
                      AppSizes.spacingL,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                AppStrings.showingVolumes.tr(
                                  args: ['${books.length}'],
                                ),
                                style: textTheme.bodySmall,
                              ),
                            ),
                            Text(
                              AppStrings.sortedByPopularity.tr(),
                              style: textTheme.labelLarge?.copyWith(
                                color: context.isDark
                                    ? colors.secondary
                                    : colors.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.spacingM),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: books.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount:
                                ResponsiveHelper.gridCrossAxisCount(context),
                            crossAxisSpacing: AppSizes.spacingM,
                            mainAxisSpacing: AppSizes.spacingM,
                            childAspectRatio:
                                ResponsiveHelper.bookGridAspectRatio(context),
                          ),
                          itemBuilder: (context, index) {
                            final book = books[index];
                            return FittedBox(
                              fit: BoxFit.contain,
                              child: BookCard(
                                title: book.title,
                                author: book.author,
                                coverUrl: book.coverUrl,
                                rating: book.rating,
                                isAvailable: book.isAvailable,
                                isFavorite: _favoriteIds.contains(book.id),
                                onTap: () => _openBook(book),
                                onFavoriteTap: () => setState(() {
                                  if (!_favoriteIds.add(book.id)) {
                                    _favoriteIds.remove(book.id);
                                  }
                                }),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
