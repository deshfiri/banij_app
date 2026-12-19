import 'package:intl/intl.dart';

/// Tones and dates for the supplier's KYC screen.
abstract final class SupplierKycUi {
  /// A round's status as a tone word (`success`, `danger`, `warning`,
  /// `info`): approved is good, rejected or closed is bad, a draft or a
  /// round sent back waits on the supplier, anything else is with a
  /// reviewer.
  static String tone(String status) {
    final s = status.toLowerCase();
    if (RegExp('approv|verified|accept').hasMatch(s)) return 'success';
    if (RegExp('reject|suspend|closed|declin|cancel').hasMatch(s)) return 'danger';
    if (RegExp('correction|return|sent_back|resubmit|draft|pending').hasMatch(s)) return 'warning';
    return 'info';
  }

  /// "2 Dec 2026" in local time.
  static String date(DateTime value) => DateFormat('d MMM yyyy').format(value.toLocal());
}
