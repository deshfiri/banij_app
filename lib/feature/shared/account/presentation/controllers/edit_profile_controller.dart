import 'package:flutter/widgets.dart';

import '../../../../../helpers/toast.dart';

/// What the Edit profile screen needs from either role: loading, whether
/// anything changed, and saving. The partner and supplier controllers hold
/// the fields and send the change.
abstract class EditProfileController extends ChangeNotifier {
  /// Sending the change.
  bool isSaving = false;

  bool _disposed = false;

  /// Loading the details to edit (a spinner instead of the form).
  bool get isLoading => false;

  /// Why the details could not be loaded; the screen offers [retry].
  String? get loadError => null;

  /// Loads the details again after [loadError].
  Future<void> retry() async {}

  /// Something differs from what is saved: Save is on, and leaving asks
  /// first.
  bool get hasChanges;

  /// Under the photo: the person's name and a second line.
  String get displayName;
  String? get displaySubtitle;

  /// The first problem with the fields, or null when they can be sent.
  @protected
  String? validate();

  /// Sends the change, with its own success or error toast. True when it
  /// was saved.
  @protected
  Future<bool> submit();

  /// Validates and saves. True when saved: the screen then closes.
  Future<bool> save() async {
    if (isSaving) return false;
    final error = validate();
    if (error != null) {
      ToastUtil.showErrorMessage(error);
      return false;
    }
    isSaving = true;
    notify();
    try {
      return await submit();
    } finally {
      isSaving = false;
      notify();
    }
  }

  /// Rebuilds the screen as [fields] are typed in (Save turns on or off).
  @protected
  void rebuildOnChange(List<TextEditingController> fields) {
    for (final field in fields) {
      field.addListener(notify);
    }
  }

  @protected
  void notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
