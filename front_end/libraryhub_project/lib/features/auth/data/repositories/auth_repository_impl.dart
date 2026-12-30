import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:libraryhub/core/network/api_error.dart';
import 'package:libraryhub/core/storage/secure_token_storage.dart';
import 'package:libraryhub/features/auth/data/datasources/auth_api_client.dart';
import 'package:libraryhub/features/auth/data/models/auth_models.dart';
import 'package:libraryhub/features/auth/domain/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApiClient apiClient;
  final SecureTokenStorage secureTokenStorage;

  AuthRepositoryImpl({
    required this.apiClient,
    required this.secureTokenStorage,
  });

  ApiFailure _failure(DioException error) {
    debugPrint('========== DIO ERROR ==========');
    debugPrint('TYPE: ${error.type}');
    debugPrint('MESSAGE: ${error.message}');
    debugPrint('URI: ${error.requestOptions.uri}');
    debugPrint('ERROR: ${error.error}');
    debugPrint('STATUS: ${error.response?.statusCode}');
    debugPrint('RESPONSE: ${error.response?.data}');
    debugPrint('===============================');
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    if (data != null) {
      return ApiFailure.fromResponse(statusCode, data);
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return ApiFailure(
          message: 'Could not connect to the server before the connection timed out.',
          statusCode: statusCode,
        );
      case DioExceptionType.sendTimeout:
        return ApiFailure(
          message: 'The request could not be sent before the send timeout.',
          statusCode: statusCode,
        );
      case DioExceptionType.receiveTimeout:
        return ApiFailure(
          message: 'The server did not respond before the receive timeout.',
          statusCode: statusCode,
        );
      case DioExceptionType.connectionError:
        return ApiFailure(
          message: 'Unable to connect to the server.',
          statusCode: statusCode,
        );
      default:
        return ApiFailure(
          message: 'Network request failed.',
          statusCode: statusCode,
        );
    }
  }

  @override
  Future<RegisterResponse> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      return await apiClient.register({
        'name': name,
        'phone': phone,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });
    } on DioException catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<LoginResponse> login({
    required String phone,
    required String password,
  }) async {
    try {
      return await apiClient.login({'phone': phone, 'password': password});
    } on DioException catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<OtpResponse> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    try {
      return await apiClient.verifyEmailOtp({'email': email, 'otp': otp});
    } on DioException catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<OtpResponse> resendEmailOtp({required String email}) async {
    try {
      return await apiClient.resendEmailOtp({'email': email});
    } on DioException catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<CurrentUser> getCurrentUser() async {
    try {
      return await apiClient.getCurrentUser();
    } on DioException catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<LogoutResponse> logout() async {
    try {
      return await apiClient.logout();
    } on DioException catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> saveToken(String token) => secureTokenStorage.saveToken(token);

  @override
  Future<String?> readToken() => secureTokenStorage.readToken();

  @override
  Future<void> deleteToken() => secureTokenStorage.deleteToken();
}
