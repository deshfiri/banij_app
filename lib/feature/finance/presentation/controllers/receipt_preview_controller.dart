import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import '../widgets/receipt_preview/receipt_preview_strings.dart';

/// What the receipt preview shows and saves.
class ReceiptPreviewDocument {
  final String title; // 'Invoice' or 'Receipt'
  final String docNo; // e.g. INV-2026-0841 or REC-9942
  final String clientOrGateway; // Client Name or Payment Gateway
  final String date;
  final String dueDateOrTime;
  final String amount;
  final String status; // PAID, PENDING, OVERDUE, VERIFIED
  final bool isInvoice;

  const ReceiptPreviewDocument({
    required this.title,
    required this.docNo,
    required this.clientOrGateway,
    required this.date,
    required this.dueDateOrTime,
    required this.amount,
    required this.status,
    required this.isInvoice,
  });
}

/// State of the receipt preview sheet: its own English / বাংলা switch
/// (English first) and saving a text copy of the document to the phone.
class ReceiptPreviewController extends ChangeNotifier {
  final ReceiptPreviewDocument document;
  bool isBengali = false;
  bool isDownloading = false;
  bool _disposed = false;

  ReceiptPreviewController(this.document);

  /// [key]'s text in the sheet's current language.
  String t(String key) => receiptPreviewText(key, bengali: isBengali);

  void toggleLanguage() {
    isBengali = !isBengali;
    _notify();
  }

  /// Writes `<docNo>.txt` to Downloads (the app's documents folder where
  /// there is none) and returns it, keeping the button busy for a second
  /// after writing. Failures reach the caller.
  Future<File> saveToPhone() async {
    isDownloading = true;
    _notify();
    try {
      final directory = await downloadDirectory();
      final file = File('${directory.path}/${document.docNo}.txt');
      await file.writeAsString(_fileContent(file.path));
      await Future.delayed(const Duration(milliseconds: 1000));
      return file;
    } finally {
      isDownloading = false;
      _notify();
    }
  }

  String _fileContent(String path) => '''
=============================================
${document.isInvoice ? t('invoice_type') : t('money_receipt')}
=============================================
Document No: ${document.docNo}
Date: ${document.date}
Client/Gateway: ${document.clientOrGateway}
Amount: ${document.amount}
Status: ${document.status}
---------------------------------------------
Saved to Phone Storage: $path
=============================================
''';

  /// Downloads on the phone: the public Download folder on Android (the
  /// app's external folder if it can't be made), else the documents folder.
  @protected
  Future<Directory> downloadDirectory() async {
    Directory? directory;
    if (Platform.isAndroid) {
      directory = await getDownloadsDirectory();
      directory ??= Directory('/storage/emulated/0/Download');
      if (!await directory.exists()) {
        try {
          await directory.create(recursive: true);
        } catch (_) {
          directory = await getExternalStorageDirectory();
        }
      }
    } else {
      directory =
          await getDownloadsDirectory() ??
          await getApplicationDocumentsDirectory();
    }
    return directory ?? await getApplicationDocumentsDirectory();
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
