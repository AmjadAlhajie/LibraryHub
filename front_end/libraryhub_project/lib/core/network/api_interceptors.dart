import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:libraryhub/core/storage/secure_token_storage.dart';

class ApiInterceptor extends Interceptor {
  static const _startedAtKey = 'apiRequestStartedAt';
  final SecureTokenStorage secureTokenStorage;

  ApiInterceptor(this.secureTokenStorage);

  String _safeUrl(RequestOptions options) {
    final uri = options.uri;
    return '${uri.scheme}://${uri.host}'
        '${uri.hasPort ? ':${uri.port}' : ''}${uri.path}';
  }

  String _safeHeaders(Map<String, dynamic> headers) {
    return headers.entries
        .map((entry) {
          final name = entry.key;
          final lowerName = name.toLowerCase();
          if (lowerName == 'accept' || lowerName == 'content-type') {
            return '$name=${entry.value}';
          }
          return '$name=<redacted>';
        })
        .join(', ');
  }

  int? _elapsedMilliseconds(RequestOptions options) {
    final startedAt = options.extra[_startedAtKey];
    if (startedAt is! int) return null;
    return (DateTime.now().microsecondsSinceEpoch - startedAt) ~/ 1000;
  }

  String _safeErrorDetails(DioException error) {
    final details =
        error.error?.toString() ?? error.message ?? 'no additional details';
    return details
        .replaceAll(
          RegExp(r'\bbearer\s+[A-Za-z0-9._~+/-]+=*', caseSensitive: false),
          'Bearer <redacted>',
        )
        .replaceAllMapped(
          RegExp(
            r'\b(authorization|password|otp|token|secret|api[_-]?key|app.?password)(\s*[:=]\s*)[^\s,;&]+',
            caseSensitive: false,
          ),
          (match) => '${match[1]}${match[2]}<redacted>',
        );
  }

  void _log(String message) {
    if (kDebugMode) {
      debugPrint('[LibraryHub API] $message');
    }
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.extra[_startedAtKey] = DateTime.now().microsecondsSinceEpoch;
    final token = await secureTokenStorage.readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    _log(
      '--> ${options.method} ${_safeUrl(options)} '
      'headers={${_safeHeaders(options.headers)}}',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    _log(
      '<-- ${response.statusCode} ${options.method} ${_safeUrl(options)} '
      'elapsed=${_elapsedMilliseconds(options)}ms',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await secureTokenStorage.deleteToken();
    }
    final options = err.requestOptions;
    _log(
      '<-- error ${options.method} ${_safeUrl(options)} '
      'dioType=${err.type.name} status=${err.response?.statusCode ?? 'none'} '
      'underlying=${err.error?.runtimeType ?? 'none'}: '
      '${_safeErrorDetails(err)} '
      'elapsed=${_elapsedMilliseconds(options)}ms',
    );
    handler.next(err);
  }
}
