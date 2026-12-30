import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:libraryhub/features/auth/data/models/auth_models.dart';

part 'auth_api_client.g.dart';

@RestApi()
abstract class AuthApiClient {
  factory AuthApiClient(Dio dio, {String baseUrl}) = _AuthApiClient;

  @POST('/register')
  Future<RegisterResponse> register(
    @Body() Map<String, dynamic> body,
  );

  @POST('/login')
  Future<LoginResponse> login(
    @Body() Map<String, dynamic> body,
  );

  @POST('/verify-email-otp')
  Future<OtpResponse> verifyEmailOtp(
    @Body() Map<String, dynamic> body,
  );

  @POST('/resend-email-otp')
  Future<OtpResponse> resendEmailOtp(
    @Body() Map<String, dynamic> body,
  );

  @GET('/user')
  Future<CurrentUser> getCurrentUser();

  @POST('/logout')
  Future<LogoutResponse> logout();
}
