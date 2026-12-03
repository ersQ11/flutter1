part 'not_found_exception.dart';
part 'server_exception.dart';
part 'no_connection_exception.dart';
sealed class ApiException implements Exception {
  const ApiException();
}



class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

class BadResponseException extends ApiException {
  const BadResponseException([this.detail]);
  final String? detail;
}
