import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/blocs/blocs.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/widgets/book_card.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/midad_dialogs.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class SearchPage extends StatefulWidget {
  final String initialQuery;
  final bool embedded;

  const SearchPage({super.key, this.initialQuery = '', this.embedded = false});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final TextEditingController _searchController;
  String _query = '';
  bool _availableOnly = false;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _searchController = TextEditingController(text: _query);
    final booksBloc = context.read<BooksBloc>();
    booksBloc.add(const LoadRecentSearches());
    if (_query.trim().isNotEmpty) {
      booksBloc.add(
        SearchBooksEvent(
          query: _query,
          categoryId: booksBloc.state.selectedCategoryId,
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    final booksBloc = context.read<BooksBloc>();
    booksBloc.add(
      SearchBooksEvent(
        query: value,
        categoryId: booksBloc.state.selectedCategoryId,
      ),
    );
  }

  void _submitQuery(String value) {
    final booksBloc = context.read<BooksBloc>();
    booksBloc.add(SaveSearchQuery(value));
    booksBloc.add(
      SearchBooksEvent(
        query: value,
        categoryId: booksBloc.state.selectedCategoryId,
      ),
    );
  }

  void _applyRecent(String value) {
    _searchController.text = value;
    _searchController.selection = TextSelection.collapsed(offset: value.length);
    _onQueryChanged(value);
  }

  void _openBook(BookModel book) {
    context.pushNamed(AppRoutes.bookDetails, arguments: book);
  }

  Future<void> _openFilterSheet() async {
    var available = _availableOnly;
    await MidadDialogs.showMidadBottomSheet<void>(
      context,
      child: StatefulBuilder(
        builder: (sheetContext, setSheetState) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.filterBooks.tr(),
                      style: sheetContext.textTheme.titleLarge,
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
                style: sheetContext.textTheme.labelLarge,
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
              Row(
                children: [
                  Expanded(
                    child: MidadButton(
                      label: AppStrings.reset.tr(),
                      variant: MidadButtonVariant.outlined,
                      onPressed: () {
                        setSheetState(() => available = false);
                        setState(() => _availableOnly = false);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSizes.spacingS),
                  Expanded(
                    child: MidadButton(
                      label: AppStrings.applyFilters.tr(),
                      onPressed: () {
                        setState(() => _availableOnly = available);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BooksBloc, BooksState>(
      builder: (context, booksState) {
        final hasQuery = _query.trim().isNotEmpty;
        final results = booksState.searchResults
            .where((book) => !_availableOnly || book.isAvailable)
            .toList();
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
                        onSubmitted: _submitQuery,
                        decoration: InputDecoration(
                          hintText: AppStrings.searchHint.tr(),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                          ),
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
                        style: context.textTheme.bodyLarge,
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
                    ? _buildResults(context, booksState, results)
                    : _buildRecent(context, booksState.recentSearches),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecent(BuildContext context, List<String> recentSearches) {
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
              if (recentSearches.isNotEmpty)
                TextButton(
                  onPressed: () => context.read<BooksBloc>().add(
                    const ClearRecentSearches(),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spacingXS,
                      vertical: AppSizes.spacingXXS,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(AppStrings.clear.tr()),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.spacingS),
          if (recentSearches.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.spacingM),
              child: Text(AppStrings.noData.tr(), style: textTheme.bodyMedium),
            )
          else
            Wrap(
              spacing: AppSizes.spacingXS,
              runSpacing: AppSizes.spacingXS,
              children: [
                for (final term in recentSearches)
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

  Widget _buildResults(
    BuildContext context,
    BooksState state,
    List<BookModel> results,
  ) {
    if (state.isSearching) return const MidadLoadingWidget();
    if (state.errorMessage != null) {
      return MidadErrorWidget(message: state.errorMessage!);
    }
    if (results.isEmpty) {
      return MidadEmptyWidget(
        icon: Icons.search_off_rounded,
        title: AppStrings.noSearchResults.tr(),
      );
    }

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSizes.pagePadding,
        AppSizes.spacingXS,
        AppSizes.pagePadding,
        AppSizes.spacingL,
      ),
      children: [
        Text(
          AppStrings.resultsWithCount.tr(args: ['${results.length}']),
          style: context.textTheme.titleLarge,
        ),
        const SizedBox(height: AppSizes.spacingS),
        for (final book in results)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.spacingS),
            child: BlocBuilder<FavoritesBloc, FavoritesState>(
              builder: (context, favorites) => BookCard(
                title: book.name,
                author: book.author,
                coverUrl: null,
                rating: null,
                shelf: null,
                isAvailable: book.isAvailable,
                isHorizontal: true,
                isFavorite: favorites.favoriteIds.contains(book.id),
                onTap: () => _openBook(book),
                onFavoriteTap: () => context.read<FavoritesBloc>().add(
                  ToggleFavoriteEvent(book),
                ),
              ),
            ),
          ),
      ],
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
            style: context.textTheme.labelLarge?.copyWith(
              color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
