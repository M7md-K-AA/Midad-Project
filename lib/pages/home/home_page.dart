import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/widgets/book_card.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/book_model.dart';
import 'package:midad_project/models/dummy_data.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class HomePage extends StatefulWidget {
  final String userName;
  final List<Book> books;
  final bool hasUnreadNotifications;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onSearchTap;
  final ValueChanged<Book>? onBookTap;
  final VoidCallback? onViewAllFeatured;
  final VoidCallback? onViewAllRecent;

  /// When true, the page runs inside [MainShellPage] and skips its own
  /// safe area and paper texture to avoid nesting duplicates.
  final bool embedded;

  const HomePage({
    super.key,
    this.userName = DummyData.userFirstName,
    this.books = DummyData.allBooks,
    this.hasUnreadNotifications = true,
    this.onNotificationsTap,
    this.onSearchTap,
    this.onBookTap,
    this.onViewAllFeatured,
    this.onViewAllRecent,
    this.embedded = false,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const String _allCategoryKey = 'all';

  String _selectedCategory = _allCategoryKey;
  final Set<String> _favoriteIds = {};

  List<String> get _categories {
    final result = <String>[_allCategoryKey];
    for (final book in widget.books) {
      if (!result.contains(book.category)) result.add(book.category);
    }
    return result;
  }

  List<Book> get _filteredBooks {
    if (_selectedCategory == _allCategoryKey) return widget.books;
    return widget.books
        .where((book) => book.category == _selectedCategory)
        .toList();
  }

  List<Book> get _featured => _filteredBooks.take(3).toList();

  List<Book> get _recent => _filteredBooks.length > 3
      ? _filteredBooks.skip(3).toList()
      : _filteredBooks.take(2).toList();

  void _openBook(Book book) {
    final onBookTap = widget.onBookTap;
    if (onBookTap != null) {
      onBookTap(book);
    } else {
      context.pushNamed(AppRoutes.bookDetails, arguments: book);
    }
  }

  void _openAllBooks() {
    final onViewAllFeatured = widget.onViewAllFeatured;
    if (onViewAllFeatured != null) {
      onViewAllFeatured();
    } else {
      context.pushNamed(AppRoutes.viewAllBooks);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return ParchmentScaffold(
      safeArea: !widget.embedded,
      usePaperTexture: !widget.embedded,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSizes.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Greeting header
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
                        Text(
                          '${AppStrings.goodMorning.tr()} ${widget.userName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.spacingS),
                  _NotificationsButton(
                    hasUnread: widget.hasUnreadNotifications,
                    onTap: () {
                      final onNotificationsTap = widget.onNotificationsTap;
                      if (onNotificationsTap != null) {
                        onNotificationsTap();
                      } else {
                        context.pushNamed(AppRoutes.notifications);
                      }
                    },
                  ),
                ],
              ),
            ),

            // Search trigger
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
                  onTap: () {
                    final onSearchTap = widget.onSearchTap;
                    if (onSearchTap != null) {
                      onSearchTap();
                    } else {
                      context.pushNamed(AppRoutes.search);
                    }
                  },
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

            // Category chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.pagePadding,
              ),
              child: Row(
                children: [
                  for (final category in _categories)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSizes.spacingXS,
                      ),
                      child: _CategoryChip(
                        label: category == _allCategoryKey
                            ? AppStrings.allBooks.tr()
                            : category,
                        selected: category == _selectedCategory,
                        onTap: () =>
                            setState(() => _selectedCategory = category),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: AppSizes.spacingL),

            // Featured books
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.pagePadding,
              ),
              child: SectionHeader(
                title: AppStrings.featuredBooks.tr(),
                actionLabel: AppStrings.viewAll.tr(),
                onAction: _openAllBooks,
              ),
            ),
            const SizedBox(height: AppSizes.spacingS),
            SizedBox(
              height: 300,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.pagePadding,
                ),
                itemCount: _featured.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSizes.spacingM),
                itemBuilder: (context, index) {
                  final book = _featured[index];
                  return BookCard(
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
                  );
                },
              ),
            ),

            const SizedBox(height: AppSizes.spacingL),

            // Recently added
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.pagePadding,
              ),
              child: SectionHeader(
                title: AppStrings.recentlyAdded.tr(),
                actionLabel: AppStrings.viewAll.tr(),
                onAction: () {
                  final onViewAllRecent = widget.onViewAllRecent;
                  if (onViewAllRecent != null) {
                    onViewAllRecent();
                  } else {
                    context.pushNamed(AppRoutes.viewAllBooks);
                  }
                },
              ),
            ),
            const SizedBox(height: AppSizes.spacingS),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.pagePadding,
              ),
              child: Column(
                children: [
                  for (final book in _recent)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSizes.spacingS,
                      ),
                      child: BookCard(
                        title: book.title,
                        author: book.author,
                        coverUrl: book.coverUrl,
                        rating: book.rating,
                        shelf: book.shelf,
                        isAvailable: book.isAvailable,
                        isHorizontal: true,
                        isFavorite: _favoriteIds.contains(book.id),
                        onTap: () => _openBook(book),
                        onFavoriteTap: () => setState(() {
                          if (!_favoriteIds.add(book.id)) {
                            _favoriteIds.remove(book.id);
                          }
                        }),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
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
    final textTheme = context.textTheme;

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
            style: textTheme.labelLarge?.copyWith(
              color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
