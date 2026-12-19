import 'package:flutter/widgets.dart';

import '../../../../../providers/invoice_provider.dart';
import '../../model/invoice_list_model.dart';
import '../../model/receipt_list_model.dart';

/// State of Invoices & Receipts: the search text, applied on the device to
/// the invoices and receipts [invoices] loads, and which tab opens first.
/// Owns the search box's text.
class InvoicesReceiptsController extends ChangeNotifier {
  /// The app-wide invoice and receipt lists (`GET /invoices`,
  /// `GET /receipts`), loaded once and shared with Account.
  final InvoiceProvider invoices;

  /// 0 opens on Invoices, 1 on Payment Receipts.
  final int initialIndex;

  /// The search box's text; [onSearchChanged] applies each keystroke.
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  bool _disposed = false;

  /// [initialTab] is `'Invoices'` or `'Receipts'`.
  InvoicesReceiptsController({
    required this.invoices,
    String initialTab = 'Invoices',
  }) : initialIndex = initialTab == 'Receipts' ? 1 : 0;

  /// The search text in lower case, as the lists are matched against it.
  String get query => searchQuery.toLowerCase();

  /// Loads the list behind tab [index] (0 invoices, 1 receipts) unless it
  /// is already loaded or loading.
  void loadTab(int index) {
    if (index == 0) {
      invoices.fetchInvoices();
    } else {
      invoices.fetchReceipts();
    }
  }

  void onSearchChanged(String value) {
    searchQuery = value;
    _notify();
  }

  /// The search box's clear button: empties the box and shows everything.
  void clearSearch() {
    searchController.clear();
    searchQuery = '';
    _notify();
  }

  /// Invoices whose number, purpose or status contains the search text.
  List<InvoiceItemModel> filterInvoices(List<InvoiceItemModel> all) {
    final query = this.query;
    return all.where((invoice) {
      return (invoice.number ?? '').toLowerCase().contains(query) ||
          invoice.displayPurpose.toLowerCase().contains(query) ||
          invoice.displayStatus.toLowerCase().contains(query);
    }).toList();
  }

  /// Receipts whose number, gateway or status contains the search text.
  List<ReceiptItemModel> filterReceipts(List<ReceiptItemModel> all) {
    final query = this.query;
    return all.where((receipt) {
      return receipt.displayNumber.toLowerCase().contains(query) ||
          receipt.displayGateway.toLowerCase().contains(query) ||
          receipt.displayStatus.toLowerCase().contains(query);
    }).toList();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    searchController.dispose();
    super.dispose();
  }
}
