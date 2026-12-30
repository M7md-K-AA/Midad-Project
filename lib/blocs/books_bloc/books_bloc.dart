import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/errors/api_exception.dart';
import 'package:midad_project/core/services/cache_service.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/services/book_service.dart';
import 'package:midad_project/services/category_service.dart';

part 'books_event.dart';
part 'books_state.dart';

class BooksBloc extends Bloc<BooksEvent, BooksState> {
  final BookService _bookService;
  final CategoryService _categoryService;
  final CacheService _cacheService;
  int _searchGeneration = 0;

  BooksBloc(this._bookService, this._categoryService, this._cacheService)
    : super(const BooksState()) {
    on<LoadHomeCatalogEvent>(_onLoadHomeCatalog);
    on<FilterBooksByCategoryEvent>(_onSelectBookCategory);
    on<SearchBooksEvent>(_onSearchBooks);
    on<ClearBookSearch>(_onClearBookSearch);
    on<LoadRecentSearches>(_onLoadRecentSearches);
    on<SaveSearchQuery>(_onSaveSearchQuery);
    on<ClearRecentSearches>(_onClearRecentSearches);
  }

  Future<void> _onLoadHomeCatalog(
    LoadHomeCatalogEvent event,
    Emitter<BooksState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearErrorMessage: true));
    try {
      final categoriesFuture = _categoryService.getCategories();
      final booksFuture = _bookService.getBooks();
      await Future.wait([categoriesFuture, booksFuture]);
      final categoriesResponse = await categoriesFuture;
      final booksResponse = await booksFuture;
      emit(
        state.copyWith(
          categories: categoriesResponse.data ?? const [],
          books: booksResponse.data ?? const [],
          isLoading: false,
          clearErrorMessage: true,
        ),
      );
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _failure(error)));
    }
  }

  void _onSelectBookCategory(
    FilterBooksByCategoryEvent event,
    Emitter<BooksState> emit,
  ) {
    emit(
      event.categoryId == null
          ? state.copyWith(clearSelectedCategory: true)
          : state.copyWith(selectedCategoryId: event.categoryId),
    );
  }

  Future<void> _onSearchBooks(
    SearchBooksEvent event,
    Emitter<BooksState> emit,
  ) async {
    final query = event.query.trim();
    final generation = ++_searchGeneration;
    if (query.isEmpty) {
      emit(state.copyWith(searchResults: const [], isSearching: false));
      return;
    }

    emit(state.copyWith(isSearching: true, clearErrorMessage: true));
    try {
      final response = await _bookService.getBooks(
        categoryId: event.categoryId,
        search: query,
      );
      if (generation != _searchGeneration) return;
      emit(
        state.copyWith(
          searchResults: response.data ?? const [],
          isSearching: false,
        ),
      );
    } catch (error) {
      if (generation != _searchGeneration) return;
      emit(state.copyWith(isSearching: false, errorMessage: _failure(error)));
    }
  }

  void _onClearBookSearch(ClearBookSearch event, Emitter<BooksState> emit) {
    _searchGeneration++;
    emit(state.copyWith(searchResults: const [], isSearching: false));
  }

  Future<void> _onLoadRecentSearches(
    LoadRecentSearches event,
    Emitter<BooksState> emit,
  ) async {
    try {
      emit(state.copyWith(recentSearches: _cacheService.recentSearches));
    } catch (error) {
      emit(state.copyWith(errorMessage: _failure(error)));
    }
  }

  Future<void> _onSaveSearchQuery(
    SaveSearchQuery event,
    Emitter<BooksState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) return;
    try {
      final recent = [
        query,
        ...state.recentSearches.where(
          (item) => item.toLowerCase() != query.toLowerCase(),
        ),
      ].take(8).toList();
      await _cacheService.setRecentSearches(recent);
      emit(state.copyWith(recentSearches: recent));
    } catch (error) {
      emit(state.copyWith(errorMessage: _failure(error)));
    }
  }

  Future<void> _onClearRecentSearches(
    ClearRecentSearches event,
    Emitter<BooksState> emit,
  ) async {
    try {
      await _cacheService.clearRecentSearches();
      emit(state.copyWith(recentSearches: const []));
    } catch (error) {
      emit(state.copyWith(errorMessage: _failure(error)));
    }
  }

  String _failure(Object error) => error is ApiException
      ? error.message
      : AppStrings.somethingWentWrong.tr();
}
