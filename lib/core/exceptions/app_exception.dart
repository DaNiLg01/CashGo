/// Базовый класс для всех исключений приложения
class AppException implements Exception {
  final String message;
  final String code;

  const AppException(this.message, {this.code = 'UNKNOWN'});

  @override
  String toString() => 'AppException: $message (Code: $code)';
}

/// Исключение при работе с базой данных
class DatabaseException extends AppException {
  const DatabaseException(String message)
      : super(message, code: 'DB_ERROR');
}

/// ✅ НОВОЕ: Исключение валидации данных (для Use Cases)
class ValidationException extends AppException {
  const ValidationException(String message)
      : super(message, code: 'VALIDATION_ERROR');
}

/// Исключение сети
class NetworkException extends AppException {
  const NetworkException(String message)
      : super(message, code: 'NETWORK_ERROR');
}