import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libraryhub/core/network/api_error.dart';
import 'package:libraryhub/features/library/data/models/library_models.dart';
import 'package:libraryhub/features/library/domain/library_repository.dart';

class NotificationsState {
  final List<AppNotification> notifications;
  final int unreadCount;
  final bool loading;
  final String? error;

  const NotificationsState({
    this.notifications = const [],
    this.unreadCount = 0,
    this.loading = false,
    this.error,
  });
}

class NotificationsCubit extends Cubit<NotificationsState> {
  final LibraryRepository repository;

  NotificationsCubit(this.repository) : super(const NotificationsState());

  Future<void> load() async {
    emit(NotificationsState(
      notifications: state.notifications,
      unreadCount: state.unreadCount,
      loading: true,
    ));
    try {
      final notifications = await repository.getNotifications();
      final unreadCount = await repository.getUnreadNotificationCount();
      emit(
        NotificationsState(
          notifications: notifications,
          unreadCount: unreadCount,
        ),
      );
    } on ApiFailure catch (failure) {
      emit(
        NotificationsState(
          notifications: state.notifications,
          unreadCount: state.unreadCount,
          error: failure.message,
        ),
      );
    }
  }

  Future<bool> markRead(String id) async {
    try {
      await repository.markNotificationRead(id);
      await load();
      return state.error == null;
    } on ApiFailure catch (failure) {
      emit(
        NotificationsState(
          notifications: state.notifications,
          unreadCount: state.unreadCount,
          error: failure.message,
        ),
      );
      return false;
    }
  }

  Future<bool> markAllRead() async {
    try {
      await repository.markAllNotificationsRead();
      await load();
      return state.error == null;
    } on ApiFailure catch (failure) {
      emit(
        NotificationsState(
          notifications: state.notifications,
          unreadCount: state.unreadCount,
          error: failure.message,
        ),
      );
      return false;
    }
  }
}
