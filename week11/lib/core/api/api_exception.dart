part 'no_connection_exception.dart';
sealed class ApiException implements Exception {
  const ApiException();
}


class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}

class NotFoundException extends ApiException {
  const NotFoundException();
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

class BadResponseException extends ApiException {
  const BadResponseException([this.detail]);
  final String? detail;
}
