part of 'favorites_bloc.dart';

class FavoritesState extends Equatable {
  final List<BookModel> favorites;
  final Set<int> favoriteIds;
  final bool isLoading;
  final String? errorMessage;
  final String? feedbackMessage;

  const FavoritesState({
    this.favorites = const [],
    this.favoriteIds = const {},
    this.isLoading = false,
    this.errorMessage,
    this.feedbackMessage,
  });

  FavoritesState copyWith({
    List<BookModel>? favorites,
    Set<int>? favoriteIds,
    bool? isLoading,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? feedbackMessage,
    bool clearFeedbackMessage = false,
  }) {
    return FavoritesState(
      favorites: favorites ?? this.favorites,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      feedbackMessage: clearFeedbackMessage
          ? null
          : feedbackMessage ?? this.feedbackMessage,
    );
  }

  @override
  List<Object?> get props => [
    favorites,
    favoriteIds,
    isLoading,
    errorMessage,
    feedbackMessage,
  ];
}
