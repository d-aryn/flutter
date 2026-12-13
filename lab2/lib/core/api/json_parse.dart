import 'api_exception.dart';

/// A cast that fails inside fromJson is a [BadResponseException] naming the
/// resource and the field — not a red screen. Used by every repository.
T parseJson<T>(String resource, T Function() read) {
  try {
    return read();
  } on TypeError catch (e) {
    throw BadResponseException('$resource: $e');
  } on FormatException catch (e) {
    throw BadResponseException('$resource: ${e.message}');
  }
}
