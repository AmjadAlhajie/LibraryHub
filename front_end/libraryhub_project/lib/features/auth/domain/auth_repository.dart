import 'package:libraryhub/features/auth/data/models/auth_models.dart';

abstract class AuthRepository {
  Future<RegisterResponse> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirmation,
  });

  Future<LoginResponse> login({
    required String phone,
    required String password,
  });

  Future<OtpResponse> verifyEmailOtp({
    required String email,
    required String otp,
  });

  Future<OtpResponse> resendEmailOtp({
    required String email,
  });

  Future<CurrentUser> getCurrentUser();

  Future<LogoutResponse> logout();

  Future<void> saveToken(String token);
  Future<String?> readToken();
  Future<void> deleteToken();
}
