import 'package:flutter_test/flutter_test.dart';
import 'package:libraryhub/core/network/api_error.dart';
import 'package:libraryhub/features/auth/data/models/auth_models.dart';
import 'package:libraryhub/features/auth/domain/auth_repository.dart';
import 'package:libraryhub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:libraryhub/features/auth/presentation/cubit/otp_cubit.dart';

class FakeAuthRepository implements AuthRepository {
  String? token;
  bool loginShouldFailBeforeVerification = false;

  @override
  Future<RegisterResponse> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    return const RegisterResponse(
      message: 'Registration successful. Verification OTP sent.',
      status: 'otp_sent',
      email: 'customer@example.com',
      expiresInSeconds: 600,
      resendAvailableInSeconds: 60,
    );
  }

  @override
  Future<LoginResponse> login({
    required String phone,
    required String password,
  }) async {
    if (loginShouldFailBeforeVerification) {
      throw const ApiFailure(
        message: 'Email verification is required.',
        statusCode: 403,
        status: 'email_not_verified',
        email: 'customer@example.com',
      );
    }
    return const LoginResponse(
      message: 'Login Successful',
      token: '1|test-token',
    );
  }

  @override
  Future<OtpResponse> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    return const OtpResponse(
      message: 'Email verified successfully.',
      status: 'verified',
      verified: true,
    );
  }

  @override
  Future<OtpResponse> resendEmailOtp({
    required String email,
  }) async {
    return const OtpResponse(
      message: 'A new verification OTP has been sent.',
      status: 'otp_sent',
      resendAvailableInSeconds: 60,
    );
  }

  @override
  Future<CurrentUser> getCurrentUser() async {
    return const CurrentUser(
      id: 1,
      name: 'Customer',
      phone: '0999000000',
      email: 'customer@example.com',
      emailVerifiedAt: '2026-12-28T00:00:00.000000Z',
    );
  }

  @override
  Future<LogoutResponse> logout() async {
    return const LogoutResponse(message: 'Logout Successful');
  }

  @override
  Future<void> saveToken(String value) async {
    token = value;
  }

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> deleteToken() async {
    token = null;
  }
}

void main() {
  test('login stores the token and becomes authenticated', () async {
    final repository = FakeAuthRepository();
    final cubit = AuthCubit(repository);

    await cubit.login(
      phone: '0999000000',
      password: 'secret123',
    );

    expect(repository.token, '1|test-token');
    expect(cubit.state, isA<Authenticated>());
    await cubit.close();
  });

  test('login before verification returns email-not-verified state', () async {
    final repository = FakeAuthRepository()
      ..loginShouldFailBeforeVerification = true;
    final cubit = AuthCubit(repository);

    await cubit.login(
      phone: '0999000000',
      password: 'secret123',
    );

    final state = cubit.state as Unauthenticated;
    expect(state.failure?.status, 'email_not_verified');
    expect(state.failure?.email, 'customer@example.com');
    expect(repository.token, isNull);
    await cubit.close();
  });

  test('logout removes the local token', () async {
    final repository = FakeAuthRepository();
    await repository.saveToken('1|test-token');
    final cubit = AuthCubit(repository);

    await cubit.logout();

    expect(repository.token, isNull);
    expect(cubit.state, isA<Unauthenticated>());
    await cubit.close();
  });

  test('OTP verification reaches verified state', () async {
    final cubit = OtpCubit(FakeAuthRepository());

    await cubit.verify(
      email: 'customer@example.com',
      otp: '123456',
    );

    expect(cubit.state, isA<OtpVerified>());
    await cubit.close();
  });
}
