import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/errors/api_exception.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/services/notification_service.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationService _service;

  NotificationsBloc(this._service) : super(const NotificationsState()) {
    on<LoadNotificationsEvent>(_onLoad);
    on<MarkNotificationReadEvent>(_onMarkRead);
    on<MarkAllNotificationsReadEvent>(_onMarkAllRead);
  }

  Future<void> _onLoad(
    LoadNotificationsEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearErrorMessage: true));
    try {
      final response = await _service.getNotifications();
      emit(
        state.copyWith(
          notifications: response.data ?? const [],
          isLoading: false,
        ),
      );
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _failure(error)));
    }
  }

  Future<void> _onMarkRead(
    MarkNotificationReadEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    final index = state.notifications.indexWhere((item) => item.id == event.id);
    if (index < 0 ||
        state.notifications[index].isRead ||
        state.markingReadIds.contains(event.id)) {
      return;
    }
    final previous = state.notifications;
    final updated = [...previous];
    updated[index] = updated[index].copyWith(readAt: DateTime.now());
    emit(
      state.copyWith(
        notifications: updated,
        markingReadIds: {...state.markingReadIds, event.id},
        clearErrorMessage: true,
      ),
    );
    try {
      await _service.markAsRead(event.id);
      emit(
        state.copyWith(
          markingReadIds: {...state.markingReadIds}..remove(event.id),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          notifications: previous,
          markingReadIds: {...state.markingReadIds}..remove(event.id),
          errorMessage: _failure(error),
        ),
      );
    }
  }

  Future<void> _onMarkAllRead(
    MarkAllNotificationsReadEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    final previous = state.notifications;
    final now = DateTime.now();
    emit(
      state.copyWith(
        notifications: [
          for (final item in previous)
            item.isRead ? item : item.copyWith(readAt: now),
        ],
        isMarkingAllRead: true,
        clearErrorMessage: true,
      ),
    );
    try {
      await _service.markAllAsRead();
      emit(state.copyWith(isMarkingAllRead: false));
    } catch (error) {
      emit(
        state.copyWith(
          notifications: previous,
          isMarkingAllRead: false,
          errorMessage: _failure(error),
        ),
      );
    }
  }

  String _failure(Object error) => error is ApiException
      ? error.message
      : AppStrings.somethingWentWrong.tr();
}
