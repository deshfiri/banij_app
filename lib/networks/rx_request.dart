import 'dart:developer';

/// Runs a request that an Rx keeps off its stream (one record or a write):
/// a failure is logged as "[name] failed" and rethrown to the caller.
Future<T> rxRequest<T>(String name, Future<T> Function() request) async {
  try {
    return await request();
  } catch (error) {
    log('$name failed: $error');
    rethrow;
  }
}
