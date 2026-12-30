import 'package:dio/dio.dart';
import 'package:libraryhub/core/network/api_constants.dart';
import 'package:libraryhub/core/network/api_interceptors.dart';
import 'package:libraryhub/core/storage/secure_token_storage.dart';

class DioClient {
  final SecureTokenStorage secureTokenStorage;

  DioClient(this.secureTokenStorage) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(
          seconds: ApiConstants.connectTimeoutSeconds,
        ),
        receiveTimeout: const Duration(
          seconds: ApiConstants.receiveTimeoutSeconds,
        ),
        sendTimeout: const Duration(seconds: ApiConstants.sendTimeoutSeconds),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(ApiInterceptor(secureTokenStorage));
  }

  late final Dio dio;
}
