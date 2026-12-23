import 'package:flutter/foundation.dart';

/// State of the date and time sheet: the month on show, the chosen day and
/// the chosen time on a 12-hour clock.
class CouponDateTimeController extends ChangeNotifier {
  /// How many years ahead the calendar goes.
  static const _yearsAhead = 3;

  /// The earliest moment that can be chosen.
  final DateTime earliest;
  final DateTime _lastMonth;

  DateTime _day;
  DateTime _month;
  int _hour;
  int _minute;
  bool _isPm;

  CouponDateTimeController({required DateTime initial, required this.earliest})
      : _day = _dayOf(initial),
        _month = DateTime(initial.year, initial.month),
        _hour = initial.hour % 12 == 0 ? 12 : initial.hour % 12,
        _minute = initial.minute,
        _isPm = initial.hour >= 12,
        _lastMonth = DateTime(earliest.year + _yearsAhead, earliest.month);

  static DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

  DateTime get day => _day;

  /// First day of the month on show.
  DateTime get month => _month;

  /// 1 to 12.
  int get hour => _hour;
  int get minute => _minute;
  bool get isPm => _isPm;

  /// The chosen day and time together.
  DateTime get value => DateTime(_day.year, _day.month, _day.day, _hour % 12 + (_isPm ? 12 : 0), _minute);

  /// False when the time falls before [earliest] on its first day.
  bool get isValid => !value.isBefore(earliest);

  bool get hasPreviousMonth => _month.isAfter(DateTime(earliest.year, earliest.month));
  bool get hasNextMonth => _month.isBefore(_lastMonth);

  bool canSelect(DateTime day) => !day.isBefore(_dayOf(earliest));

  void selectDay(DateTime day) {
    if (!canSelect(day)) return;
    _day = _dayOf(day);
    notifyListeners();
  }

  void showPreviousMonth() => _showMonth(hasPreviousMonth, -1);
  void showNextMonth() => _showMonth(hasNextMonth, 1);

  void _showMonth(bool allowed, int step) {
    if (!allowed) return;
    _month = DateTime(_month.year, _month.month + step);
    notifyListeners();
  }

  void setHour(int hour) {
    _hour = hour;
    notifyListeners();
  }

  void setMinute(int minute) {
    _minute = minute;
    notifyListeners();
  }

  void setPm(bool isPm) {
    _isPm = isPm;
    notifyListeners();
  }
}
