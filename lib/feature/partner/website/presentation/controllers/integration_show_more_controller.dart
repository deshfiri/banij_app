import 'package:flutter/foundation.dart';

/// Whether a long integration list shows every row or only the first
/// [initialCount].
class IntegrationShowMoreController extends ChangeNotifier {
  /// Rows shown before "Show all".
  static const initialCount = 5;

  bool showAll = false;

  bool _disposed = false;

  /// How many of [count] rows are shown.
  int shownOf(int count) => showAll ? count : count.clamp(0, initialCount);

  /// More than [initialCount] rows, so the toggle is offered.
  bool canExpand(int count) => count > initialCount;

  void toggle() {
    showAll = !showAll;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
