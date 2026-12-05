import 'package:intl/intl.dart';

/// An API date as shown on the payable detail ("5 Dec 2026, 10:00 AM",
/// local time); empty stays empty and an unparsable value is shown as is.
String formatSupplierPayableDate(String value) {
  if (value.isEmpty) return '';
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  return DateFormat('d MMM yyyy, h:mm a').format(date.toLocal());
}
