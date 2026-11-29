/// The company printed as the seller on downloaded invoices.
///
/// Fill these with the registered details. Empty values are left off the
/// invoice, so nothing made up is ever printed.
abstract final class InvoiceIssuer {
  /// Registered company name, under the logo.
  static const String name = 'Banij';

  /// Registered address, one entry per line.
  static const List<String> addressLines = [];

  static const String phone = '';
  static const String email = '';
  static const String website = '';

  /// VAT registration (BIN) or tax ID; printed as "BIN: …".
  static const String taxId = '';

  /// Contact line for the footer ("support@… · +880…"), from the values above.
  static String get contactLine => [email, phone, website].where((v) => v.isNotEmpty).join('  ·  ');
}
