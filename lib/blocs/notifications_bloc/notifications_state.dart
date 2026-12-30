part of 'notifications_bloc.dart';

class NotificationsState extends Equatable {
  final List<NotificationModel> notifications;
  final Set<String> markingReadIds;
  final bool isLoading;
  final bool isMarkingAllRead;
  final String? errorMessage;

  const NotificationsState({
    this.notifications = const [],
    this.markingReadIds = const {},
    this.isLoading = false,
    this.isMarkingAllRead = false,
    this.errorMessage,
  });

  List<NotificationModel> get unreadNotifications =>
      notifications.where((item) => !item.isRead).toList();

  NotificationsState copyWith({
    List<NotificationModel>? notifications,
    Set<String>? markingReadIds,
    bool? isLoading,
    bool? isMarkingAllRead,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      markingReadIds: markingReadIds ?? this.markingReadIds,
      isLoading: isLoading ?? this.isLoading,
      isMarkingAllRead: isMarkingAllRead ?? this.isMarkingAllRead,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    notifications,
    markingReadIds,
    isLoading,
    isMarkingAllRead,
    errorMessage,
  ];
}
