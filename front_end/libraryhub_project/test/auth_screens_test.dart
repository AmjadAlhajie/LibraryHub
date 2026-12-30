import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libraryhub/core/network/api_error.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/features/auth/data/models/auth_models.dart';
import 'package:libraryhub/features/auth/domain/auth_repository.dart';
import 'package:libraryhub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:libraryhub/features/auth/presentation/pages/login_screen.dart';
import 'package:libraryhub/features/auth/presentation/pages/sign_up_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepository implements AuthRepository {
  Map<String, String>? registration;

  @override
  Future<RegisterResponse> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    registration = {
      'name': name,
      'phone': phone,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
    };
    return const RegisterResponse(
      message: 'Verification OTP sent.',
      status: 'otp_sent',
      email: 'reader@example.com',
      resendAvailableInSeconds: 60,
    );
  }

  @override
  Future<LoginResponse> login({
    required String phone,
    required String password,
  }) async {
    throw const ApiFailure(message: 'Unexpected login request.');
  }

  @override
  Future<OtpResponse> verifyEmailOtp({
    required String email,
    required String otp,
  }) async => const OtpResponse(message: '', status: 'verified');

  @override
  Future<OtpResponse> resendEmailOtp({required String email}) async =>
      const OtpResponse(message: '', status: 'otp_sent');

  @override
  Future<CurrentUser> getCurrentUser() async => const CurrentUser(
    id: 1,
    name: 'Reader',
    phone: '0912345678',
  );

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

Future<void> _pumpAuthApp(
  WidgetTester tester, {
  required AuthCubit cubit,
  required Widget home,
}) async {
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      startLocale: const Locale('en'),
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: Builder(
        builder: (context) => ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          child: MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: home,
            routes: {
              Routes.signUpScreen: (_) => SignUpScreen(cubit: cubit),
              Routes.otpScreen: (_) =>
                  const Scaffold(body: Center(child: Text('OTP_DESTINATION'))),
            },
          ),
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('login shows phone/password and navigates to sign up', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    final repository = _FakeAuthRepository();
    final cubit = AuthCubit(repository);
    await _pumpAuthApp(
      tester,
      cubit: cubit,
      home: LoginScreen(cubit: cubit),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text("Don't have an account? Sign Up"));
    await tester.tap(find.text("Don't have an account? Sign Up"));
    await tester.pumpAndSettle();

    expect(find.text('Create Your Account'), findsOneWidget);
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(5));
    expect(tester.takeException(), isNull);

    for (final size in [const Size(393, 852), const Size(768, 1024)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(5));
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Already have an account? Sign In'));
      await tester.tap(find.text('Already have an account? Sign In'));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text("Don't have an account? Sign Up"));
      await tester.tap(find.text("Don't have an account? Sign Up"));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(5));
    }

    await tester.binding.setSurfaceSize(const Size(320, 568));
    await tester.pumpAndSettle();
    const values = [
      'Reader Name',
      '0912345678',
      'reader@example.com',
      'password123',
      'password123',
    ];
    for (var index = 0; index < values.length; index++) {
      await tester.ensureVisible(fields.at(index));
      await tester.enterText(fields.at(index), values[index]);
    }

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(repository.registration, {
      'name': 'Reader Name',
      'phone': '0912345678',
      'email': 'reader@example.com',
      'password': 'password123',
      'password_confirmation': 'password123',
    });
    expect(find.text('OTP_DESTINATION'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await cubit.close();
    await tester.binding.setSurfaceSize(null);
  });
}
