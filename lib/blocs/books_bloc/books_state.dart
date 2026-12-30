part of 'books_bloc.dart';

class BooksState extends Equatable {
  final List<CategoryModel> categories;
  final List<BookModel> books;
  final List<BookModel> searchResults;
  final int? selectedCategoryId;
  final bool isLoading;
  final bool isSearching;
  final String? errorMessage;
  final List<String> recentSearches;

  const BooksState({
    this.categories = const [],
    this.books = const [],
    this.searchResults = const [],
    this.selectedCategoryId,
    this.isLoading = false,
    this.isSearching = false,
    this.errorMessage,
    this.recentSearches = const [],
  });

  List<BookModel> get filteredBooks {
    final categoryId = selectedCategoryId;
    if (categoryId == null) return books;
    return books.where((book) => book.categoryId == categoryId).toList();
  }

  BooksState copyWith({
    List<CategoryModel>? categories,
    List<BookModel>? books,
    List<BookModel>? searchResults,
    int? selectedCategoryId,
    bool clearSelectedCategory = false,
    bool? isLoading,
    bool? isSearching,
    String? errorMessage,
    bool clearErrorMessage = false,
    List<String>? recentSearches,
  }) {
    return BooksState(
      categories: categories ?? this.categories,
      books: books ?? this.books,
      searchResults: searchResults ?? this.searchResults,
      selectedCategoryId: clearSelectedCategory
          ? null
          : selectedCategoryId ?? this.selectedCategoryId,
      isLoading: isLoading ?? this.isLoading,
      isSearching: isSearching ?? this.isSearching,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      recentSearches: recentSearches ?? this.recentSearches,
    );
  }

  @override
  List<Object?> get props => [
    categories,
    books,
    searchResults,
    selectedCategoryId,
    isLoading,
    isSearching,
    errorMessage,
    recentSearches,
  ];
}
