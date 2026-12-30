import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/blocs/auth_bloc/auth_bloc.dart';
import 'package:midad_project/blocs/blocs.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/di/service_locator.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_router.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/widgets/book_card.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';
import 'package:midad_project/services/auth_service.dart';

class HomePage extends StatelessWidget {
  final VoidCallback? onSearchTap;
  final bool embedded;

  const HomePage({super.key, this.onSearchTap, this.embedded = false});

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<BooksBloc>();
    final completed = bloc.stream
        .skipWhile((state) => !state.isLoading)
        .firstWhere((state) => !state.isLoading);
    bloc.add(const LoadHomeCatalogEvent());
    await completed;
  }

  void _openBook(BuildContext context, BookModel book) {
    context.pushNamed(AppRoutes.bookDetails, arguments: book);
  }

  void _openAll(
    BuildContext context, {
    required String title,
    required List<BookModel> books,
  }) {
    context.pushNamed(
      AppRoutes.viewAllBooks,
      arguments: ViewAllBooksArgs(title: title, books: books),
    );
  }

  Widget _bookCard(
    BuildContext context,
    BookModel book, {
    bool horizontal = false,
  }) {
    return BlocBuilder<FavoritesBloc, FavoritesState>(
      builder: (context, favorites) => BookCard(
        title: book.name,
        author: book.author,
        coverUrl: null,
        rating: null,
        shelf: null,
        isAvailable: book.isAvailable,
        isFavorite: favorites.favoriteIds.contains(book.id),
        isHorizontal: horizontal,
        onTap: () => _openBook(context, book),
        onFavoriteTap: () =>
            context.read<FavoritesBloc>().add(ToggleFavoriteEvent(book)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BooksBloc, BooksState>(
      builder: (context, state) {
        final colors = context.colors;
        final textTheme = context.textTheme;
        if (state.isLoading && state.books.isEmpty) {
          return ParchmentScaffold(
            safeArea: !embedded,
            usePaperTexture: !embedded,
            body: const MidadLoadingWidget(),
          );
        }
        if (state.errorMessage != null && state.books.isEmpty) {
          return ParchmentScaffold(
            safeArea: !embedded,
            usePaperTexture: !embedded,
            body: MidadErrorWidget(
              message: state.errorMessage!,
              onRetry: () =>
                  context.read<BooksBloc>().add(const LoadHomeCatalogEvent()),
            ),
          );
        }
        if (!state.isLoading && state.books.isEmpty) {
          return ParchmentScaffold(
            safeArea: !embedded,
            usePaperTexture: !embedded,
            body: RefreshIndicator(
              onRefresh: () => _refresh(context),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.6,
                    child: MidadEmptyWidget(
                      icon: Icons.menu_book_outlined,
                      title: AppStrings.noData.tr(),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final books = state.filteredBooks;
        final featured = books.take(3).toList();
        final recent = [...books]
          ..sort((a, b) {
            final bDate = b.createdAt;
            final aDate = a.createdAt;
            if (aDate == null) return bDate == null ? 0 : 1;
            if (bDate == null) return -1;
            return bDate.compareTo(aDate);
          });
        final recentBooks = recent.take(3).toList();

        return ParchmentScaffold(
          safeArea: !embedded,
          usePaperTexture: !embedded,
          body: RefreshIndicator(
            onRefresh: () => _refresh(context),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: AppSizes.spacingL),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.appName.tr(),
                              style: textTheme.labelLarge?.copyWith(
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(height: AppSizes.spacingXXS),
                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, authState) {
                                final user = authState is AuthAuthenticated
                                    ? authState.user
                                    : sl<AuthService>().getCachedUser();
                                final name = user?.name.trim() ?? '';
                                final firstName = name.isEmpty
                                    ? ''
                                    : name.split(RegExp(r'\s+')).first;
                                return Text(
                                  '${AppStrings.goodMorning.tr()} $firstName',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.headlineMedium,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSizes.spacingS),
                      BlocBuilder<NotificationsBloc, NotificationsState>(
                        builder: (context, notificationState) =>
                            _NotificationsButton(
                              hasUnread: notificationState
                                  .unreadNotifications
                                  .isNotEmpty,
                              onTap: () =>
                                  context.pushNamed(AppRoutes.notifications),
                            ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.pagePadding,
                  ),
                  child: Material(
                    color: colors.surfaceContainerHigh,
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: context.isDark
                            ? colors.outlineVariant
                            : colors.secondary.withValues(alpha: 0.45),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap:
                          onSearchTap ??
                          () => context.pushNamed(AppRoutes.search),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spacingM,
                          vertical: AppSizes.spacingS,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppSizes.spacingS),
                            Expanded(
                              child: Text(
                                AppStrings.searchHint.tr(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodyMedium,
                              ),
                            ),
                            const SizedBox(width: AppSizes.spacingS),
                            Icon(
                              Icons.tune_rounded,
                              size: 20,
                              color: colors.secondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.spacingL),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.pagePadding,
                  ),
                  child: Row(
                    children: [
                      _CategoryChip(
                        label: AppStrings.allBooks.tr(),
                        selected: state.selectedCategoryId == null,
                        onTap: () => context.read<BooksBloc>().add(
                          const FilterBooksByCategoryEvent(null),
                        ),
                      ),
                      for (final category in state.categories)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: AppSizes.spacingXS,
                          ),
                          child: _CategoryChip(
                            label: category.name,
                            selected: category.id == state.selectedCategoryId,
                            onTap: () => context.read<BooksBloc>().add(
                              FilterBooksByCategoryEvent(category.id),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.spacingL),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.pagePadding,
                  ),
                  child: SectionHeader(
                    title: AppStrings.featuredBooks.tr(),
                    actionLabel: AppStrings.viewAll.tr(),
                    onAction: () => _openAll(
                      context,
                      title: AppStrings.featuredBooks.tr(),
                      books: featured,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.spacingS),
                if (featured.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.pagePadding,
                    ),
                    child: Text(
                      AppStrings.noData.tr(),
                      style: textTheme.bodyMedium,
                    ),
                  )
                else
                  SizedBox(
                    height: 300,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.pagePadding,
                      ),
                      itemCount: featured.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSizes.spacingM),
                      itemBuilder: (context, index) =>
                          _bookCard(context, featured[index]),
                    ),
                  ),
                const SizedBox(height: AppSizes.spacingL),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.pagePadding,
                  ),
                  child: SectionHeader(
                    title: AppStrings.recentlyAdded.tr(),
                    actionLabel: AppStrings.viewAll.tr(),
                    onAction: () => _openAll(
                      context,
                      title: AppStrings.recentlyAdded.tr(),
                      books: recentBooks,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.spacingS),
                if (recentBooks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.pagePadding,
                    ),
                    child: Text(
                      AppStrings.noData.tr(),
                      style: textTheme.bodyMedium,
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.pagePadding,
                    ),
                    child: Column(
                      children: [
                        for (final book in recentBooks)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSizes.spacingS,
                            ),
                            child: _bookCard(context, book, horizontal: true),
                          ),
                      ],
                    ),
                  ),
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.all(AppSizes.pagePadding),
                    child: Text(
                      state.errorMessage!,
                      style: textTheme.bodySmall?.copyWith(color: colors.error),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NotificationsButton extends StatelessWidget {
  final bool hasUnread;
  final VoidCallback onTap;

  const _NotificationsButton({required this.hasUnread, required this.onTap});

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
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.notifications_outlined,
                size: 22,
                color: colors.onSurface,
              ),
              if (hasUnread)
                PositionedDirectional(
                  top: 10,
                  end: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected ? colors.primary : colors.surfaceContainer,
      shape: StadiumBorder(
        side: selected
            ? BorderSide.none
            : BorderSide(
                color: context.isDark
                    ? colors.outlineVariant
                    : colors.secondary.withValues(alpha: 0.40),
              ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacingM,
            vertical: AppSizes.spacingXS,
          ),
          child: Text(
            label,
            style: context.textTheme.labelLarge?.copyWith(
              color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
