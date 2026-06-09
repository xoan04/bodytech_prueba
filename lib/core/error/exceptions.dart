class ServerException implements Exception {
  ServerException(this.message);

  final String message;

  @override
  String toString() => 'ServerException: $message';
}

class CacheException implements Exception {
  CacheException(this.message);

  final String message;

  @override
  String toString() => 'CacheException: $message';
}

class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => 'AuthException: $message';
}

class NetworkException implements Exception {
  NetworkException([this.message = 'Sin conexión a internet']);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}
