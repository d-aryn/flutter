/// Everything that can go wrong on the wire, as a closed set.
/// Screens `switch` on it with no `default` — a new subclass does not
/// compile until every screen has decided what to show for it.
sealed class ApiException implements Exception {
  const ApiException();
}

/// No answer at all: no network, DNS, a timeout. → Retry.
final class NoConnectionException extends ApiException {
  const NoConnectionException();

  @override
  String toString() => 'NoConnectionException';
}

/// 401 — the token is missing, expired or wrong. → sign in again.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException();

  @override
  String toString() => 'UnauthorizedException';
}

/// 404 — the thing is not there (any more).
final class NotFoundException extends ApiException {
  const NotFoundException([this.resource]);
  final String? resource;

  @override
  String toString() => 'NotFoundException($resource)';
}

/// Any other 4xx — our request was wrong; the server may say why.
final class BadRequestException extends ApiException {
  const BadRequestException(this.status, [this.message]);
  final int status;
  final String? message;

  @override
  String toString() => 'BadRequestException($status, $message)';
}

/// 5xx — their server failed. → Retry later.
final class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;

  @override
  String toString() => 'ServerException($status)';
}

/// A body we could not read: not JSON, a wrong type, a wrong status.
/// A bug report, not a Retry.
final class BadResponseException extends ApiException {
  const BadResponseException(this.detail);
  final String detail;

  @override
  String toString() => 'BadResponseException($detail)';
}
