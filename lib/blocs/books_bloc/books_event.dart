part of 'books_bloc.dart';

abstract class BooksEvent extends Equatable {
  const BooksEvent();

  @override
  List<Object?> get props => [];
}

class LoadHomeCatalogEvent extends BooksEvent {
  const LoadHomeCatalogEvent();
}

class FilterBooksByCategoryEvent extends BooksEvent {
  final int? categoryId;

  const FilterBooksByCategoryEvent(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class SearchBooksEvent extends BooksEvent {
  final String query;
  final int? categoryId;

  const SearchBooksEvent({required this.query, this.categoryId});

  @override
  List<Object?> get props => [query, categoryId];
}

class ClearBookSearch extends BooksEvent {
  const ClearBookSearch();
}

class LoadRecentSearches extends BooksEvent {
  const LoadRecentSearches();
}

class SaveSearchQuery extends BooksEvent {
  final String query;

  const SaveSearchQuery(this.query);

  @override
  List<Object?> get props => [query];
}

class ClearRecentSearches extends BooksEvent {
  const ClearRecentSearches();
}
