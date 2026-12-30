import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libraryhub/core/di/injection.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/features/library/data/models/library_models.dart';
import 'package:libraryhub/features/library/domain/library_repository.dart';
import 'package:libraryhub/features/library/presentation/cubit/notifications_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/profile_cubit.dart';
import 'package:libraryhub/features/library/presentation/pages/notifications_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NotificationsRepository extends Fake implements LibraryRepository {
  final List<AppNotification> notifications = [
    const AppNotification(
      id: 'notice-1',
      title: 'Order sent',
      body: 'Your order has been sent.',
    ),
  ];

  @override
  Future<List<AppNotification>> getNotifications() async =>
      List<AppNotification>.of(notifications);

  @override
  Future<int> getUnreadNotificationCount() async =>
      notifications.where((notification) => !notification.isRead).length;

  @override
  Future<void> markNotificationRead(String id) async {
    final index = notifications.indexWhere(
      (notification) => notification.id == id,
    );
    if (index >= 0) {
      final notification = notifications[index];
      notifications[index] = AppNotification(
        id: notification.id,
        title: notification.title,
        body: notification.body,
        readAt: DateTime.now().toIso8601String(),
      );
    }
  }

  @override
  Future<void> markAllNotificationsRead() async {
    for (var index = 0; index < notifications.length; index++) {
      final notification = notifications[index];
      notifications[index] = AppNotification(
        id: notification.id,
        title: notification.title,
        body: notification.body,
        readAt: DateTime.now().toIso8601String(),
      );
    }
  }

  @override
  Future<UserProfile> getProfile() async =>
      const UserProfile(name: 'Reader', phone: '0912345678');
}

Future<void> _pumpLocalized(WidgetTester tester, Widget home) async {
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      startLocale: const Locale('en'),
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: Builder(
        builder: (context) => ScreenUtilInit(
          designSize: const Size(375, 812),
          child: MaterialApp(
            theme: buildAppTheme(),
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: home,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await getIt.reset();
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('notification inbox renders items and supports mark all read', (
    tester,
  ) async {
    final repository = _NotificationsRepository();
    final notificationsCubit = NotificationsCubit(repository);
    getIt.registerSingleton<ProfileCubit>(ProfileCubit(repository));

    await _pumpLocalized(
      tester,
      NotificationsScreen(cubit: notificationsCubit),
    );

    expect(find.text('Order sent'), findsOneWidget);
    expect(notificationsCubit.state.unreadCount, 1);
    await tester.tap(find.text('Mark all as read'));
    await tester.pumpAndSettle();

    expect(notificationsCubit.state.unreadCount, 0);
    expect(repository.notifications.single.isRead, isTrue);
    expect(tester.takeException(), isNull);
  });
}
