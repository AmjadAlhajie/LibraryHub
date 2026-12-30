import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libraryhub/core/network/api_constants.dart';
import 'package:libraryhub/features/auth/data/datasources/auth_api_client.dart';

class _RouteCaptureAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = switch (options.uri.path) {
      '/api/register' => '{"message":"OTP sent","status":"otp_sent","email":"reader@example.com"}',
      '/api/login' => '{"message":"Login Successful","token":"test-token"}',
      '/api/verify-email-otp' =>
        '{"message":"Verified","status":"verified","verified":true}',
      '/api/resend-email-otp' => '{"message":"OTP sent","status":"otp_sent"}',
      '/api/user' => '{"id":1,"name":"Reader","phone":"0912345678"}',
      '/api/logout' => '{"message":"Logout Successful"}',
      _ => throw StateError('Unexpected API path'),
    };

    return ResponseBody.fromString(
      response,
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('physical-device default points to USB-reversed host loopback', () {
    expect(ApiConstants.baseUrl, 'http://127.0.0.1:8000/api');
  });

  test('Retrofit composes the /api prefix for every auth endpoint', () async {
    final dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
    final adapter = _RouteCaptureAdapter();
    dio.httpClientAdapter = adapter;
    final api = AuthApiClient(dio);

    await api.register({
      'name': 'Reader',
      'phone': '0912345678',
      'email': 'reader@example.com',
      'password': 'test-password',
      'password_confirmation': 'test-password',
    });
    await api.login({'phone': '0912345678', 'password': 'test-password'});
    await api.verifyEmailOtp({'email': 'reader@example.com', 'otp': '000000'});
    await api.resendEmailOtp({'email': 'reader@example.com'});
    await api.getCurrentUser();
    await api.logout();

    expect(adapter.requests.map((request) => request.uri.path), [
      '/api/register',
      '/api/login',
      '/api/verify-email-otp',
      '/api/resend-email-otp',
      '/api/user',
      '/api/logout',
    ]);
    expect(adapter.requests.map((request) => request.method), [
      'POST',
      'POST',
      'POST',
      'POST',
      'GET',
      'POST',
    ]);
    expect(
      adapter.requests.every(
        (request) =>
            request.uri.scheme == 'http' &&
            request.uri.host == '127.0.0.1' &&
            request.uri.port == 8000,
      ),
      isTrue,
    );
    dio.close(force: true);
  });
}
