class RegisterResponse {
  final String message;
  final String status;
  final String email;
  final int? expiresInSeconds;
  final int? resendAvailableInSeconds;
  final bool? resendAvailable;

  const RegisterResponse({
    required this.message,
    required this.status,
    required this.email,
    this.expiresInSeconds,
    this.resendAvailableInSeconds,
    this.resendAvailable,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      message: json['message']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      expiresInSeconds: json['expires_in_seconds'] is int
          ? json['expires_in_seconds'] as int
          : null,
      resendAvailableInSeconds: json['resend_available_in_seconds'] is int
          ? json['resend_available_in_seconds'] as int
          : null,
      resendAvailable: json['resend_available'] is bool
          ? json['resend_available'] as bool
          : null,
    );
  }
}

class OtpResponse {
  final String message;
  final String status;
  final int? expiresInSeconds;
  final int? resendAvailableInSeconds;
  final int? retryAfterSeconds;
  final int? attemptsRemaining;
  final bool? verified;

  const OtpResponse({
    required this.message,
    required this.status,
    this.expiresInSeconds,
    this.resendAvailableInSeconds,
    this.retryAfterSeconds,
    this.attemptsRemaining,
    this.verified,
  });

  factory OtpResponse.fromJson(Map<String, dynamic> json) {
    return OtpResponse(
      message: json['message']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      expiresInSeconds: json['expires_in_seconds'] is int
          ? json['expires_in_seconds'] as int
          : null,
      resendAvailableInSeconds: json['resend_available_in_seconds'] is int
          ? json['resend_available_in_seconds'] as int
          : null,
      retryAfterSeconds: json['retry_after_seconds'] is int
          ? json['retry_after_seconds'] as int
          : null,
      attemptsRemaining: json['attempts_remaining'] is int
          ? json['attempts_remaining'] as int
          : null,
      verified: json['verified'] is bool
          ? json['verified'] as bool
          : null,
    );
  }
}

class LoginResponse {
  final String message;
  final String token;

  const LoginResponse({
    required this.message,
    required this.token,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      message: json['message']?.toString() ?? '',
      token: json['token']?.toString() ?? '',
    );
  }
}

class CurrentUser {
  final int id;
  final String name;
  final String phone;
  final String? email;
  final String? emailVerifiedAt;
  final String? createdAt;
  final String? updatedAt;

  const CurrentUser({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.emailVerifiedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory CurrentUser.fromJson(Map<String, dynamic> json) {
    return CurrentUser(
      id: json['id'] is int ? json['id'] as int : 0,
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString(),
      emailVerifiedAt: json['email_verified_at']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

class LogoutResponse {
  final String message;

  const LogoutResponse({required this.message});

  factory LogoutResponse.fromJson(Map<String, dynamic> json) {
    return LogoutResponse(
      message: json['message']?.toString() ?? '',
    );
  }
}
