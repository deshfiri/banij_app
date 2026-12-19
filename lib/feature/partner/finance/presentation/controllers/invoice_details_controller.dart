import 'package:flutter/widgets.dart';
import 'package:printing/printing.dart';

import '../../../../../providers/invoice_provider.dart';
import '../../data/invoice_pdf_service.dart';
import '../../model/invoice_detail_model.dart';
import '../../model/invoice_list_model.dart';

/// What the invoice page's file buttons do; one runs at a time.
enum InvoiceFileAction { download, print, share }

/// State of one invoice's page: loading it through [invoices] (which caches
/// each invoice by id) and which of download, print and share is running.
/// Each file action is ignored while another runs, and the running one's
/// button shows a spinner until it finishes. Failures reach the caller,
/// which says what went wrong.
class InvoiceDetailsController extends ChangeNotifier {
  /// The row tapped in the list; its number and totals show until the
  /// detail arrives and fill gaps in it.
  final InvoiceItemModel invoice;

  /// The app-wide invoice store (`GET /invoices/{id}`).
  final InvoiceProvider invoices;

  InvoiceFileAction? _running;
  bool _disposed = false;

  InvoiceDetailsController(this.invoice, {required this.invoices});

  String get invoiceId => invoice.id?.trim() ?? '';

  bool get isBusy => _running != null;
  bool get isDownloading => _running == InvoiceFileAction.download;
  bool get isPrinting => _running == InvoiceFileAction.print;
  bool get isSharing => _running == InvoiceFileAction.share;

  /// Loads the invoice; [force] reloads one already loaded.
  Future<void> load({bool force = false}) =>
      invoices.fetchInvoiceDetail(invoiceId, force: force);

  /// Loads the invoice once the first frame is drawn: the shared store
  /// notifies the screens behind this one, which must not happen mid-build.
  void loadAfterFirstFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) load();
    });
  }

  /// Saves the PDF to the phone, then awaits [onSaved] (the "downloaded"
  /// sheet) before the Download button is released.
  Future<void> download(
    InvoiceDetailModel invoice, {
    required Future<void> Function(SavedInvoicePdf saved) onSaved,
  }) {
    return _run(InvoiceFileAction.download, () async {
      final saved = await saveToDevice(invoice);
      await onSaved(saved);
    });
  }

  /// Opens the system print dialog with the PDF.
  Future<void> printInvoice(InvoiceDetailModel invoice) =>
      _run(InvoiceFileAction.print, () => layoutPdf(invoice));

  /// Opens the share sheet with the PDF.
  Future<void> share(InvoiceDetailModel invoice) =>
      _run(InvoiceFileAction.share, () => sharePdf(invoice));

  Future<void> _run(
    InvoiceFileAction action,
    Future<void> Function() task,
  ) async {
    if (isBusy) return;
    _running = action;
    _notify();
    try {
      await task();
    } finally {
      _running = null;
      _notify();
    }
  }

  @protected
  Future<SavedInvoicePdf> saveToDevice(InvoiceDetailModel invoice) =>
      InvoicePdfService.saveToDevice(invoice);

  @protected
  Future<void> layoutPdf(InvoiceDetailModel invoice) async {
    await Printing.layoutPdf(
      name: InvoicePdfService.fileName(invoice),
      onLayout: (format) => InvoicePdfService.generate(invoice, format: format),
    );
  }

  @protected
  Future<void> sharePdf(InvoiceDetailModel invoice) async {
    final bytes = await InvoicePdfService.generate(invoice);
    await Printing.sharePdf(
      bytes: bytes,
      filename: InvoicePdfService.fileName(invoice),
    );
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
