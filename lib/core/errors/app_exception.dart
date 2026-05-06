class AppException implements Exception {
  const AppException(this.message);

  final String message;
}

class NetworkException extends AppException {
  const NetworkException(super.message);
}

class TimeoutAppException extends AppException {
  const TimeoutAppException(super.message);
}

class InvalidResponseException extends AppException {
  const InvalidResponseException(super.message);
}
