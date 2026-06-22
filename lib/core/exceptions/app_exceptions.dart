/// Base class for all RouterHub exceptions.
abstract class AppException implements Exception {
  final String message;
  final String? code;

  const AppException({required this.message, this.code});

  @override
  String toString() => 'AppException[$code]: $message';
}

/// Thrown when a network-level operation fails (connection timeout, unreachable).
class NetworkException extends AppException {
  const NetworkException({required super.message, super.code});
}

/// Thrown when router authentication fails.
class AuthException extends AppException {
  final int? attemptsRemaining;

  const AuthException({required super.message, super.code, this.attemptsRemaining});
}

/// Thrown when the router fingerprinting phase fails.
class FingerprintException extends AppException {
  const FingerprintException({required super.message, super.code});
}

/// Thrown when no matching driver is found for the router.
class DriverException extends AppException {
  const DriverException({required super.message, super.code});
}

/// Thrown when a session operation fails or the session has expired.
class SessionException extends AppException {
  const SessionException({required super.message, super.code});
}

/// Thrown when a router API call returns an unexpected response.
class RouterApiException extends AppException {
  final int? statusCode;

  const RouterApiException({required super.message, super.code, this.statusCode});
}
