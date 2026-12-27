import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../model/website_coupon_model.dart';

/// Checks for the coupon form; each returns a message to translate, or
/// null when the value is fine.
abstract final class NewCouponRules {
  static final _money = RegExp(r'^\d+(\.\d{1,2})?$');

  static String? code(String value) => value.trim().isEmpty ? 'Please enter a coupon code' : null;

  static String? amount(String value, CouponDiscountType type) {
    final amount = _money.hasMatch(value.trim()) ? double.parse(value.trim()) : 0;
    if (amount <= 0) return 'Enter an amount above 0';
    if (type == CouponDiscountType.percentage && amount > 100) return 'A percentage cannot be over 100';
    return null;
  }

  static String? minimumOrder(String value) =>
      value.trim().isEmpty || _money.hasMatch(value.trim()) ? null : 'Enter an amount like 500 or 500.50';

  /// A use limit: blank for no limit.
  static String? limit(String value) {
    if (value.trim().isEmpty) return null;
    return (int.tryParse(value.trim()) ?? 0) < 1 ? 'Enter 1 or more' : null;
  }
}

/// State of the coupon form, blank or filled in from the coupon being edited,
/// and the coupon it makes. Notifies on every change so the summary follows
/// along.
class NewCouponController extends ChangeNotifier {
  static const _defaultRun = Duration(days: 30);

  /// The coupon being edited; null for a new one.
  final WebsiteCouponModel? _original;

  final TextEditingController code;
  final TextEditingController note;
  final TextEditingController amount;
  final TextEditingController totalUses;
  final TextEditingController usesPerCustomer;
  final TextEditingController minimumOrder;

  CouponDiscountType _discountType;
  CouponScope _scope;
  DateTime _startsAt;
  DateTime _endsAt;
  bool _isActive;
  List<String> _selectedIds;
  List<String> _selectedNames;

  NewCouponController({WebsiteCouponModel? coupon, DateTime? now})
      : this._(coupon, coupon?.startsAt ?? _toMinute(now ?? DateTime.now()));

  NewCouponController._(this._original, this._startsAt)
      : code = TextEditingController(text: _original?.code),
        note = TextEditingController(text: _original?.note),
        amount = TextEditingController(text: _plain(_original?.amount)),
        totalUses = TextEditingController(text: _plain(_original?.totalLimit)),
        usesPerCustomer = TextEditingController(text: _plain(_original?.usesPerCustomer)),
        minimumOrder = TextEditingController(text: _plain(_original?.minimumOrder)),
        _discountType = _original?.discountType ?? CouponDiscountType.fixed,
        _scope = _original?.scope ?? CouponScope.entireCart,
        _endsAt = _original?.expiresAt ?? _startsAt.add(_defaultRun),
        _isActive = _original?.isActive ?? true,
        _selectedIds = List<String>.from(_original?.selectedIds ?? []),
        _selectedNames = List<String>.from(_original?.selectedNames ?? []) {
    for (final field in _summaryFields) {
      field.addListener(notifyListeners);
    }
  }

  List<TextEditingController> get _summaryFields => [code, amount, totalUses, usesPerCustomer, minimumOrder];

  bool get isEditing => _original != null;
  CouponDiscountType get discountType => _discountType;
  CouponScope get scope => _scope;
  DateTime get startsAt => _startsAt;
  DateTime get endsAt => _endsAt;
  bool get isActive => _isActive;
  List<String> get selectedIds => _selectedIds;
  List<String> get selectedNames => _selectedNames;

  void setDiscountType(CouponDiscountType value) {
    _discountType = value;
    notifyListeners();
  }

  void setScope(CouponScope value) {
    _scope = value;
    _selectedIds = [];
    _selectedNames = [];
    notifyListeners();
  }

  void setSelectedItems(List<String> ids, List<String> names) {
    _selectedIds = ids;
    _selectedNames = names;
    notifyListeners();
  }

  /// Moves the start. An end that is no longer after it moves too, keeping
  /// how long the coupon runs.
  void setStartsAt(DateTime value) {
    final run = _endsAt.difference(_startsAt);
    _startsAt = value;
    if (!_endsAt.isAfter(value)) _endsAt = value.add(run);
    notifyListeners();
  }

  void setEndsAt(DateTime value) {
    _endsAt = value;
    notifyListeners();
  }

  void setActive(bool value) {
    _isActive = value;
    notifyListeners();
  }

  /// "Runs for 30 days".
  String get runLabel {
    final days = _endsAt.difference(_startsAt).inDays;
    return switch (days) {
      0 => 'Runs for less than a day'.tr,
      1 => 'Runs for 1 day'.tr,
      _ => 'Runs for @count days'.trParams({'count': '$days'}),
    };
  }

  /// The coupon as filled in so far, with stand-ins for what is still blank.
  WebsiteCouponModel get preview => _coupon(id: 'preview', code: _codeText.isEmpty ? 'CODE' : _codeText);

  /// The finished coupon. Check the form first.
  WebsiteCouponModel build() =>
      _coupon(id: _original?.id ?? '${DateTime.now().millisecondsSinceEpoch}', code: _codeText);

  String get _codeText => code.text.trim();

  WebsiteCouponModel _coupon({required String id, required String code}) {
    final product = _scope == _original?.scope ? _original : null;
    final titleName = _selectedNames.isNotEmpty
        ? _selectedNames.join(', ')
        : (product?.productName ?? (_scope == CouponScope.entireCart ? null : _scope.label.tr));

    return WebsiteCouponModel(
      id: id,
      code: code,
      discountType: _discountType,
      amount: _number(amount),
      scope: _scope,
      productName: titleName,
      imageAsset: product?.imageAsset,
      minimumOrder: _number(minimumOrder),
      startsAt: _startsAt,
      expiresAt: _endsAt,
      usedCount: _original?.usedCount ?? 0,
      totalLimit: int.tryParse(totalUses.text.trim()),
      usesPerCustomer: int.tryParse(usesPerCustomer.text.trim()),
      totalSaved: _original?.totalSaved ?? 0,
      note: note.text.trim(),
      isActive: _isActive,
      selectedIds: _selectedIds.isEmpty ? (_original?.selectedIds ?? []) : _selectedIds,
      selectedNames: _selectedNames.isEmpty ? (_original?.selectedNames ?? []) : _selectedNames,
    );
  }

  /// What [field] holds; 0 while it is blank or not a number.
  static num _number(TextEditingController field) => num.tryParse(field.text.trim()) ?? 0;

  /// A value as typed in its field: 1500 → "1500", none → blank.
  static String _plain(num? value) => value == null || value == 0 ? '' : NumberFormat('0.##').format(value);

  static DateTime _toMinute(DateTime t) => DateTime(t.year, t.month, t.day, t.hour, t.minute);

  @override
  void dispose() {
    for (final field in [..._summaryFields, note]) {
      field.dispose();
    }
    super.dispose();
  }
}
