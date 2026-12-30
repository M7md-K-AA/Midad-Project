import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/blocs/blocs.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/responsive_helper.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/widgets/book_card.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class ViewAllBooksPage extends StatefulWidget {
  final String? title;
  final List<BookModel>? books;

  const ViewAllBooksPage({super.key, this.title, this.books});

  @override
  State<ViewAllBooksPage> createState() => _ViewAllBooksPageState();
}

class _ViewAllBooksPageState extends State<ViewAllBooksPage> {
  @override
  void initState() {
    super.initState();
    if (widget.books == null && context.read<BooksBloc>().state.books.isEmpty) {
      context.read<BooksBloc>().add(const LoadHomeCatalogEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BooksBloc, BooksState>(
      builder: (context, state) {
        final books = widget.books ?? state.filteredBooks;
        return ParchmentScaffold(
          body: Column(
            children: [
              MidadPageHeader(
                title: widget.title ?? AppStrings.featuredBooks.tr(),
                leading: MidadBackButton(),
                trailing: MidadCircleIconButton(
                  icon: Icons.tune_rounded,
                  tooltip: AppStrings.filter.tr(),
                  onPressed: () => context.pushNamed(AppRoutes.search),
                ),
              ),
              Expanded(
                child:
                    widget.books == null &&
                        state.isLoading &&
                        state.books.isEmpty
                    ? const MidadLoadingWidget()
                    : widget.books == null &&
                          state.errorMessage != null &&
                          state.books.isEmpty
                    ? MidadErrorWidget(
                        message: state.errorMessage!,
                        onRetry: () => context.read<BooksBloc>().add(
                          const LoadHomeCatalogEvent(),
                        ),
                      )
                    : books.isEmpty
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
                                    style: context.textTheme.bodySmall,
                                  ),
                                ),
                                Text(
                                  AppStrings.sortedByPopularity.tr(),
                                  style: context.textTheme.labelLarge?.copyWith(
                                    color: context.isDark
                                        ? context.colors.secondary
                                        : context.colors.onSecondaryContainer,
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
                                        ResponsiveHelper.gridCrossAxisCount(
                                          context,
                                        ),
                                    crossAxisSpacing: AppSizes.spacingM,
                                    mainAxisSpacing: AppSizes.spacingM,
                                    childAspectRatio:
                                        ResponsiveHelper.bookGridAspectRatio(
                                          context,
                                        ),
                                  ),
                              itemBuilder: (context, index) {
                                final book = books[index];
                                return FittedBox(
                                  fit: BoxFit.contain,
                                  child:
                                      BlocBuilder<
                                        FavoritesBloc,
                                        FavoritesState
                                      >(
                                        builder: (context, favorites) =>
                                            BookCard(
                                              title: book.name,
                                              author: book.author,
                                              coverUrl: null,
                                              rating: null,
                                              shelf: null,
                                              isAvailable: book.isAvailable,
                                              isFavorite: favorites.favoriteIds
                                                  .contains(book.id),
                                              onTap: () => context.pushNamed(
                                                AppRoutes.bookDetails,
                                                arguments: book,
                                              ),
                                              onFavoriteTap: () => context
                                                  .read<FavoritesBloc>()
                                                  .add(
                                                    ToggleFavoriteEvent(book),
                                                  ),
                                            ),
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
      },
    );
  }
}
