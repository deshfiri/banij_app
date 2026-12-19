import 'package:flutter/widgets.dart';

import '../../model/website_order_models.dart';

/// State of the return request sheet: the reason chosen, how many of each
/// returnable line go back (all of it when there is only one line, else
/// none, to start), the note, whether it is being sent and the server's
/// message. [onSubmit] sends it and returns null or that message.
class ReturnRequestController extends ChangeNotifier {
  final WebsiteOrderDetail order;

  /// Reused on a retry, so a retry is the same request.
  final String idempotencyKey;
  final Future<String?> Function(ReturnRequestInput input) onSubmit;

  /// The lines that can still go back (`returnable.lines` with a max).
  final List<ReturnableLine> lines;
  late final Map<String, int> _quantities = {for (final l in lines) l.sku: lines.length == 1 ? l.max : 0};
  final TextEditingController note = TextEditingController();

  String reason = '';
  bool isSending = false;
  String? error;

  bool _disposed = false;

  ReturnRequestController({required this.order, required this.idempotencyKey, required this.onSubmit})
    : lines = order.returnable.returnableLines;

  /// How many of [sku] go back.
  int quantityOf(String sku) => _quantities[sku] ?? 0;

  /// The request as the form holds it.
  ReturnRequestInput get input =>
      ReturnRequestInput(reason: reason, lines: _quantities, note: note.text, idempotencyKey: idempotencyKey);

  /// A reason and at least one item are chosen.
  bool get isComplete => input.isComplete;

  void selectReason(String value) {
    reason = value;
    _notify();
  }

  void setQuantity(String sku, int value) {
    _quantities[sku] = value;
    _notify();
  }

  /// Sends [input] through [onSubmit]. Returns true once it succeeded (the
  /// sheet then closes and [isSending] stays true). Returns false when it
  /// is incomplete or already sending (nothing is sent), or when the
  /// server refused it ([error] then holds its message).
  Future<bool> submit() async {
    if (!input.isComplete || isSending) return false;
    isSending = true;
    error = null;
    _notify();
    final failure = await onSubmit(input);
    if (failure == null) return true;
    isSending = false;
    error = failure;
    _notify();
    return false;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    note.dispose();
    super.dispose();
  }
}
