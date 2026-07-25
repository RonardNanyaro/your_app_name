// App Exceptions
class ServerException implements Exception {
  final String message;
  ServerException(this.message);
}

class CacheException implements Exception {
  final String message;
  CacheException(this.message);
}

class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);
}

class AuthenticationException implements Exception {
  final String message;
  AuthenticationException(this.message);
}

class BluetoothException implements Exception {
  final String message;
  BluetoothException(this.message);
}

class BiometricException implements Exception {
  final String message;
  BiometricException(this.message);
}

// Error handler
class ErrorHandler {
  String getErrorMessage(dynamic error) {
    if (error is ServerException) {
      return error.message;
    } else if (error is NetworkException) {
      return 'Check your internet connection';
    } else if (error is AuthenticationException) {
      return error.message;
    } else if (error is BluetoothException) {
      return 'Bluetooth error: ${error.message}';
    } else {
      return 'An unexpected error occurred';
    }
  }
}