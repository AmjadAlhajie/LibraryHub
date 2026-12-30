import 'package:easy_localization/easy_localization.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libraryhub/core/di/injection.dart';
import 'package:libraryhub/core/network/api_error.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/core/theme/theme_cubit.dart';
import 'package:libraryhub/features/auth/data/models/auth_models.dart';
import 'package:libraryhub/features/auth/domain/auth_repository.dart';
import 'package:libraryhub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:libraryhub/features/auth/presentation/pages/customer_home_screen.dart';
import 'package:libraryhub/features/library/data/models/library_models.dart';
import 'package:libraryhub/features/library/domain/library_repository.dart';
import 'package:libraryhub/features/library/presentation/cubit/catalog_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/notifications_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/profile_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLibraryRepository implements LibraryRepository {
  @override
  Future<List<BookModel>> getBooks() async => const [
    BookModel(
      id: 1,
      title: 'The Library Book',
      author: 'A. Reader',
      description: 'A book description',
      price: 10,
      quantity: 3,
    ),
  ];

  @override
  Future<List<CategoryModel>> getCategories() async => const [
    CategoryModel(id: 1, name: 'Fiction'),
  ];

  @override
  Future<UserProfile> getProfile() async => const UserProfile(
    name: 'Reader',
    phone: '0912345678',
    email: 'reader@example.com',
  );

  @override
  Future<BookModel> getBook(int id) async => (await getBooks()).single;

  @override
  Future<List<BookModel>> getBooksByCategory(int id) async => getBooks();

  @override
  Future<List<BookModel>> searchBooks(String query) async => (await getBooks())
      .where(
        (book) =>
            book.title.toLowerCase().contains(query.toLowerCase()) ||
            book.author.toLowerCase().contains(query.toLowerCase()),
      )
      .toList();

  @override
  Future<List<BookModel>> getFavorites() async => const [];

  @override
  Future<void> addFavorite(int bookId) async {}

  @override
  Future<void> removeFavorite(int bookId) async {}

  @override
  Future<List<CartBook>> getCart() async => const [];

  @override
  Future<void> addCartBook(int bookId, int quantity) async {}

  @override
  Future<void> updateCartBook(int bookId, int quantity) async {}

  @override
  Future<void> setReturnDate(int bookId, DateTime date) async {}

  @override
  Future<void> removeCartBook(int bookId) async {}

  @override
  Future<void> clearCart() async {}

  @override
  Future<OrderModel> confirmOrder() async =>
      const OrderModel(
        id: 1,
        borrowingStatus: 'preparing',
        paymentStatus: 'pending',
        totalPrice: 10,
        books: [],
      );

  @override
  Future<List<OrderModel>> getOrders() async => const [];

  @override
  Future<ProfileUpdateResult> updateEmail(String email) async =>
      ProfileUpdateResult(
        profile: UserProfile(name: '', phone: '', email: email),
      );

  @override
  Future<List<AppNotification>> getNotifications() async => const [];

  @override
  Future<int> getUnreadNotificationCount() async => 42;

  @override
  Future<void> markNotificationRead(String id) async {}

  @override
  Future<void> markAllNotificationsRead() async {}

  @override
  Future<Map<String, dynamic>> getWallet() async => const {'balance': 0};

  @override
  Future<Map<String, dynamic>> getWalletTransactions() async => const {
    'transactions': [],
  };
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<RegisterResponse> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async => throw const ApiFailure(message: 'Not used by this test.');

  @override
  Future<LoginResponse> login({
    required String phone,
    required String password,
  }) async => throw const ApiFailure(message: 'Not used by this test.');

  @override
  Future<OtpResponse> verifyEmailOtp({
    required String email,
    required String otp,
  }) async => throw const ApiFailure(message: 'Not used by this test.');

  @override
  Future<OtpResponse> resendEmailOtp({required String email}) async =>
      throw const ApiFailure(message: 'Not used by this test.');

  @override
  Future<CurrentUser> getCurrentUser() async =>
      throw const ApiFailure(message: 'Not used by this test.');

  @override
  Future<LogoutResponse> logout() async =>
      const LogoutResponse(message: 'Logged out.');

  @override
  Future<void> saveToken(String token) async {}

  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> deleteToken() async {}
}

Future<void> _pumpHome(
  WidgetTester tester, {
  required Locale locale,
  required Size size,
  required AuthCubit authCubit,
  required CatalogCubit catalogCubit,
}) async {
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      startLocale: locale,
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: Builder(
        builder: (context) => ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          child: MaterialApp(
            theme: buildAppTheme(),
            darkTheme: buildAppTheme(brightness: Brightness.dark),
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: [
              ...context.localizationDelegates,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: CustomerHomeScreen(
              cubit: authCubit,
              catalogCubit: catalogCubit,
            ),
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

  test(
    'updating email preserves profile fields omitted by the API response',
    () async {
      final cubit = ProfileCubit(_FakeLibraryRepository());
      await cubit.load();
      await cubit.updateEmail('new@example.com');

      expect(cubit.state.profile?.name, 'Reader');
      expect(cubit.state.profile?.phone, '0912345678');
      expect(cubit.state.profile?.email, 'new@example.com');
      await cubit.close();
    },
  );

  testWidgets(
    'customer home and drawer render without overflow in Arabic RTL',
    (tester) async {
      final repository = _FakeLibraryRepository();
      final authCubit = AuthCubit(_FakeAuthRepository());
      final catalogCubit = CatalogCubit(repository);
      final profileCubit = ProfileCubit(repository);
      final themeCubit = ThemeCubit();
      getIt.registerSingleton<ProfileCubit>(profileCubit);
      getIt.registerSingleton<ThemeCubit>(themeCubit);
      getIt.registerFactory<NotificationsCubit>(
        () => NotificationsCubit(repository),
      );

      await _pumpHome(
        tester,
        locale: const Locale('ar'),
        size: const Size(320, 568),
        authCubit: authCubit,
        catalogCubit: catalogCubit,
      );

      expect(find.text('المعرفة بين يديك'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(Scaffold).first)).name,
        'rtl',
      );
      expect(catalogCubit.state.books, hasLength(1));
      final verticalScroll = find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      );
      await tester.scrollUntilVisible(
        find.text('The Library Book'),
        240,
        scrollable: verticalScroll.first,
      );
      expect(find.text('The Library Book'), findsOneWidget);
      expect(find.byType(Directionality), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.menu).first);
      await tester.pumpAndSettle();
      expect(find.text('تصفح الكتب'), findsNWidgets(2));
      final drawerScroll = find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('الإعدادات'),
        120,
        scrollable: drawerScroll.first,
      );
      expect(find.text('الإعدادات'), findsOneWidget);
      expect(find.text('reader@example.com'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('الإنجليزية'),
        120,
        scrollable: drawerScroll.first,
      );
      await tester.tap(find.text('الإنجليزية'));
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Dark'),
        120,
        scrollable: drawerScroll.first,
      );
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(themeCubit.state, ThemeMode.dark);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await profileCubit.close();
      await themeCubit.close();
      await tester.binding.setSurfaceSize(null);
    },
  );
}
