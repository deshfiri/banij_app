/// Readable error text for toasts: the error's `toString()` without Dart's
/// `Exception: ` prefix. Same output as `e.toString().replaceAll('Exception: ', '')`.
extension ApiErrorMessage on Object {
  String get apiErrorMessage => toString().replaceAll('Exception: ', '');

  /// [apiErrorMessage] when it is a reason a person can read; empty when it
  /// is a raw network failure (`DioException`, `Failure`) with nothing to
  /// show, so the screen falls back to its own message.
  String get readableApiError {
    final message = apiErrorMessage;
    return message.contains('DioException') || message.contains('Failure') ? '' : message;
  }
}
