import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/widgets/book_card.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/midad_dialogs.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/book_model.dart';
import 'package:midad_project/models/dummy_data.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class SearchPage extends StatefulWidget {
  final List<Book>? books;
  final List<String>? recentSearches;
  final String initialQuery;
  final ValueChanged<String>? onQueryChanged;
  final ValueChanged<Book>? onBookTap;

  /// When true, the page runs inside [MainShellPage] and skips its own
  /// safe area and paper texture to avoid nesting duplicates.
  final bool embedded;

  const SearchPage({
    super.key,
    this.books,
    this.recentSearches,
    this.initialQuery = '',
    this.onQueryChanged,
    this.onBookTap,
    this.embedded = false,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final TextEditingController _searchController;
  late final List<String> _recentSearches;

  String _query = '';
  bool _availableOnly = false;
  double? _minRating;
  final Set<String> _favoriteIds = {};

  List<Book> get _books => widget.books ?? DummyData.allBooks;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _searchController = TextEditingController(text: _query);
    _recentSearches = List<String>.from(
      widget.recentSearches ?? DummyData.recentSearches,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Book> get _results {
    final q = _query.trim().toLowerCase();
    return _books.where((book) {
      final matchesQuery = q.isEmpty ||
          book.title.toLowerCase().contains(q) ||
          book.author.toLowerCase().contains(q) ||
          book.category.toLowerCase().contains(q);
      final matchesAvailability = !_availableOnly || book.isAvailable;
      final matchesRating =
          _minRating == null || book.rating >= _minRating!;
      return matchesQuery && matchesAvailability && matchesRating;
    }).toList();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    widget.onQueryChanged?.call(value);
  }

  void _applyRecent(String value) {
    _searchController.text = value;
    _searchController.selection = TextSelection.collapsed(
      offset: value.length,
    );
    _onQueryChanged(value);
  }

  void _clearRecent() {
    setState(() => _recentSearches.clear());
  }

  void _openBook(Book book) {
    final onBookTap = widget.onBookTap;
    if (onBookTap != null) {
      onBookTap(book);
    } else {
      context.pushNamed(AppRoutes.bookDetails, arguments: book);
    }
  }

  Future<void> _openFilterSheet() async {
    bool available = _availableOnly;
    double? minRating = _minRating;

    await MidadDialogs.showMidadBottomSheet<void>(
      context,
      child: StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final textTheme = sheetContext.textTheme;

          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.filterBooks.tr(),
                        style: textTheme.titleLarge,
                      ),
                    ),
                    MidadCircleIconButton(
                      icon: Icons.close_rounded,
                      tooltip: AppStrings.close.tr(),
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.spacingL),
                Text(
                  AppStrings.availabilityOnly.tr(),
                  style: textTheme.labelLarge,
                ),
                const SizedBox(height: AppSizes.spacingXS),
                Row(
                  children: [
                    Expanded(
                      child: _FilterOption(
                        label: AppStrings.availableNow.tr(),
                        selected: available,
                        onTap: () => setSheetState(() => available = true),
                      ),
                    ),
                    const SizedBox(width: AppSizes.spacingS),
                    Expanded(
                      child: _FilterOption(
                        label: AppStrings.allBooks.tr(),
                        selected: !available,
                        onTap: () => setSheetState(() => available = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.spacingL),
                Text(
                  AppStrings.rating.tr(),
                  style: textTheme.labelLarge,
                ),
                const SizedBox(height: AppSizes.spacingXS),
                Wrap(
                  spacing: AppSizes.spacingXS,
                  runSpacing: AppSizes.spacingXS,
                  children: [
                    for (final rating in const [4.0, 4.5, 4.8])
                      _FilterOption(
                        label: '$rating+',
                        selected: minRating == rating,
                        onTap: () => setSheetState(() {
                          minRating = minRating == rating ? null : rating;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: AppSizes.spacingL),
                Row(
                  children: [
                    Expanded(
                      child: MidadButton(
                        label: AppStrings.reset.tr(),
                        variant: MidadButtonVariant.outlined,
                        onPressed: () {
                          setSheetState(() {
                            available = false;
                            minRating = null;
                          });
                          setState(() {
                            _availableOnly = false;
                            _minRating = null;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: AppSizes.spacingS),
                    Expanded(
                      child: MidadButton(
                        label: AppStrings.applyFilters.tr(),
                        onPressed: () {
                          setState(() {
                            _availableOnly = available;
                            _minRating = minRating;
                          });
                          Navigator.of(sheetContext).pop();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final hasQuery = _query.trim().isNotEmpty;
    final results = _results;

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
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: _onQueryChanged,
                    decoration: InputDecoration(
                      hintText: AppStrings.searchHint.tr(),
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: hasQuery
                          ? IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                              ),
                              tooltip: AppStrings.clear.tr(),
                              onPressed: () {
                                _searchController.clear();
                                _onQueryChanged('');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spacingM,
                        vertical: AppSizes.spacingS,
                      ),
                    ),
                    style: textTheme.bodyLarge,
                  ),
                ),
                const SizedBox(width: AppSizes.spacingS),
                MidadCircleIconButton(
                  icon: Icons.tune_rounded,
                  tooltip: AppStrings.filter.tr(),
                  onPressed: _openFilterSheet,
                ),
              ],
            ),
          ),
          Expanded(
            child: hasQuery
                ? _buildResults(context, results)
                : _buildRecent(context),
          ),
        ],
      ),
    );
  }

  Widget _buildRecent(BuildContext context) {
    final textTheme = context.textTheme;
    final colors = context.colors;

    return SingleChildScrollView(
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
                  AppStrings.recentSearches.tr(),
                  style: textTheme.titleLarge,
                ),
              ),
              if (_recentSearches.isNotEmpty)
                TextButton(
                  onPressed: _clearRecent,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spacingXS,
                      vertical: AppSizes.spacingXXS,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    AppStrings.clear.tr(),
                    style: textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.spacingS),
          if (_recentSearches.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.spacingM),
              child: Text(AppStrings.noData.tr(), style: textTheme.bodyMedium),
            )
          else
            Wrap(
              spacing: AppSizes.spacingXS,
              runSpacing: AppSizes.spacingXS,
              children: [
                for (final term in _recentSearches)
                  ActionChip(
                    label: Text(term),
                    onPressed: () => _applyRecent(term),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context, List<Book> results) {
    final textTheme = context.textTheme;

    if (results.isEmpty) {
      return MidadEmptyWidget(
        icon: Icons.search_off_rounded,
        title: AppStrings.noSearchResults.tr(),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSizes.pagePadding,
        AppSizes.spacingXS,
        AppSizes.pagePadding,
        AppSizes.spacingL,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.resultsWithCount.tr(args: ['${results.length}']),
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSizes.spacingS),
          for (final book in results)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.spacingS),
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
    );
  }
}

class _FilterOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterOption({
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
            vertical: AppSizes.spacingS,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.labelLarge?.copyWith(
              color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
