import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/errors/api_exception.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/services/favorite_service.dart';

part 'favorites_event.dart';
part 'favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  final FavoriteService _service;
  final Set<int> _pendingFavoriteIds = {};

  FavoritesBloc(this._service) : super(const FavoritesState()) {
    on<LoadFavoritesEvent>(_onLoad);
    on<ToggleFavoriteEvent>(_onToggle);
  }

  Future<void> _onLoad(
    LoadFavoritesEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoading: true,
        clearErrorMessage: true,
        clearFeedbackMessage: true,
      ),
    );
    try {
      final response = await _service.getFavorites();
      final favorites = response.data ?? const <BookModel>[];
      emit(
        state.copyWith(
          favorites: favorites,
          favoriteIds: {for (final book in favorites) book.id},
          isLoading: false,
        ),
      );
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _failure(error)));
    }
  }

  Future<void> _onToggle(
    ToggleFavoriteEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    final bookId = event.book.id;
    if (!_pendingFavoriteIds.add(bookId)) return;

    final previousFavorites = state.favorites;
    final previousIds = state.favoriteIds;
    final wasFavorite = previousIds.contains(bookId);
    final favorites = wasFavorite
        ? previousFavorites.where((book) => book.id != bookId).toList()
        : [...previousFavorites, event.book];
    final favoriteIds = {...previousIds};
    if (wasFavorite) {
      favoriteIds.remove(bookId);
    } else {
      favoriteIds.add(bookId);
    }
    emit(
      state.copyWith(
        favorites: favorites,
        favoriteIds: favoriteIds,
        clearErrorMessage: true,
        clearFeedbackMessage: true,
      ),
    );

    try {
      if (wasFavorite) {
        await _service.removeFavorite(bookId);
      } else {
        await _service.addFavorite(bookId);
      }
      emit(
        state.copyWith(
          feedbackMessage:
              (wasFavorite
                      ? AppStrings.removedFromFavorites
                      : AppStrings.addedToFavorites)
                  .tr(),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          favorites: previousFavorites,
          favoriteIds: previousIds,
          errorMessage: _failure(error),
          clearFeedbackMessage: true,
        ),
      );
    } finally {
      _pendingFavoriteIds.remove(bookId);
    }
  }

  String _failure(Object error) => error is ApiException
      ? error.message
      : AppStrings.somethingWentWrong.tr();
}
