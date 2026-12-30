class ApiFailure {
  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;
  final String? status;
  final String? email;

  const ApiFailure({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
    this.status,
    this.email,
  });

  factory ApiFailure.fromDio(Object error) {
    if (error is Exception) {
      return ApiFailure(message: error.toString(), statusCode: null);
    }

    return const ApiFailure(message: 'Unexpected network error');
  }

  factory ApiFailure.fromResponse(int? statusCode, dynamic data) {
    if (statusCode != null && statusCode >= 500) {
      return ApiFailure(
        message: 'The server encountered an error. Please try again later.',
        statusCode: statusCode,
      );
    }

    final message = data is Map<String, dynamic>
        ? (data['message']?.toString() ?? 'Request failed')
        : 'Request failed';
    final status = data is Map<String, dynamic>
        ? data['status']?.toString()
        : null;
    final email = data is Map<String, dynamic>
        ? data['email']?.toString()
        : null;

    final fieldErrors = <String, List<String>>{};
    if (data is Map<String, dynamic> && data['errors'] is Map) {
      final errors = data['errors'] as Map;
      for (final entry in errors.entries) {
        fieldErrors[entry.key.toString()] = (entry.value is List)
            ? (entry.value as List).map((item) => item.toString()).toList()
            : [entry.value.toString()];
      }
    }

    return ApiFailure(
      message: message,
      statusCode: statusCode,
      fieldErrors: fieldErrors,
      status: status,
      email: email,
    );
  }
}
