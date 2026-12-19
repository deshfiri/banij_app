import 'package:intl/intl.dart';

/// An API date as "5 Dec 2026, 3:04 PM" in local time; '' stays '', and a
/// date that cannot be read is shown as given.
String supplierOfferDate(String value) {
  if (value.isEmpty) return '';
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  return DateFormat('d MMM yyyy, h:mm a').format(date.toLocal());
}
