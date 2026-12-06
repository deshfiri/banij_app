/// Partner customer API paths (relative to the base URL).
abstract final class CustomerEndPoints {
  static String customers() => '/customers';

  /// [source] is the row's `kind` (`website` or `external`).
  static String customer(String source, String customer) =>
      '/customers/${Uri.encodeComponent(source)}/${Uri.encodeComponent(customer)}';
}
