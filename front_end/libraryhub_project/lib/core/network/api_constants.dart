class ApiConstants {
  ApiConstants._();

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  static const connectTimeoutSeconds = 30;
  static const receiveTimeoutSeconds = 30;
  static const sendTimeoutSeconds = 30;
}
