import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../constants/app_constants.dart';
import '../../../../helpers/di.dart';
import '../../dashboard/model/payment_status.dart';
import '../model/invoice_detail_model.dart';
import 'invoice_issuer.dart';

class InvoicePdfService {
  // Brand and neutral colours (match the app's palette).
  static const _orange = PdfColor.fromInt(0xFFFD6B04);
  static const _orangeTint = PdfColor.fromInt(0xFFFFF4EC);
  static const _ink = PdfColor.fromInt(0xFF0F172A);
  static const _muted = PdfColor.fromInt(0xFF64748B);
  static const _line = PdfColor.fromInt(0xFFE2E8F0);
  static const _band = PdfColor.fromInt(0xFFF8FAFC);
  static const _headerRow = PdfColor.fromInt(0xFF1F2937);
  static const _green = PdfColor.fromInt(0xFF059669);

  static String fileName(InvoiceDetailModel invoice) {
    final identifier = (invoice.number ?? invoice.id ?? 'invoice').replaceAll(
      RegExp(r'[^A-Za-z0-9._-]+'),
      '_',
    );
    return 'Invoice_$identifier.pdf';
  }

  /// A print-ready A4 invoice: logo and seller details, invoice number and
  /// status, dates, billed-to, line items (discounts in green), subtotal,
  /// tax, total, amount paid / balance due, the total in words, a PAID /
  /// UNPAID stamp, a QR code with the invoice reference, and the logo as a
  /// faint watermark on every page.
  static Future<Uint8List> generate(
    InvoiceDetailModel invoice, {
    PdfPageFormat format = PdfPageFormat.a4,
  }) async {
    final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSansBengali-Regular.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSansBengali-Bold.ttf'));
    final logo = pw.MemoryImage((await rootBundle.load(logoAsset)).buffer.asUint8List());
    final mark = pw.MemoryImage((await rootBundle.load(watermarkAsset)).buffer.asUint8List());

    final stamp = _Stamp.of(invoice);
    final holder = _accountHolder();
    final billToName = invoice.displayCustomer != '—' ? invoice.displayCustomer : holder?.name;

    final document = pw.Document(
      title: 'Invoice ${invoice.displayNumber}',
      author: InvoiceIssuer.name,
      creator: InvoiceIssuer.name,
      theme: pw.ThemeData.withFont(base: regular, bold: bold, italic: regular, boldItalic: bold),
    );

    document.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: format,
          margin: const pw.EdgeInsets.fromLTRB(40, 46, 40, 36),
          buildBackground: (context) => _background(mark),
        ),
        footer: _footer,
        build: (context) => [
          _header(invoice, logo, stamp),
          pw.SizedBox(height: 22),
          _metaBand(invoice, stamp),
          pw.SizedBox(height: 18),
          _parties(invoice, billToName: billToName, billToEmail: holder?.email),
          pw.SizedBox(height: 20),
          _itemsTable(invoice),
          pw.SizedBox(height: 16),
          _summary(invoice, stamp),
          pw.SizedBox(height: 24),
          _notes(invoice, stamp),
        ],
      ),
    );
    return document.save();
  }

  /// Wordmark at the top of the invoice and the mark used as watermark.
  static const logoAsset = 'assets/images/logo.png';
  static const watermarkAsset = 'assets/images/banijIcon.png';

  /// Orange bars at the top and bottom edge and the logo mark, faint and
  /// tilted, in the middle of every page.
  static pw.Widget _background(pw.ImageProvider mark) => pw.FullPage(
        ignoreMargins: true,
        child: pw.Stack(
          children: [
            pw.Positioned(left: 0, right: 0, top: 0, child: pw.Container(height: 8, color: _orange)),
            pw.Positioned(left: 0, right: 0, top: 8, child: pw.Container(height: 3, color: _orangeTint)),
            pw.Center(
              child: pw.Transform.rotate(
                angle: -0.45,
                child: pw.Opacity(opacity: 0.045, child: pw.Image(mark, width: 340)),
              ),
            ),
            pw.Positioned(left: 0, right: 0, bottom: 0, child: pw.Container(height: 4, color: _orange)),
          ],
        ),
      );

  static pw.Widget _header(InvoiceDetailModel invoice, pw.ImageProvider logo, _Stamp stamp) {
    final sellerLines = [
      ...InvoiceIssuer.addressLines,
      if (InvoiceIssuer.phone.isNotEmpty) 'Phone: ${InvoiceIssuer.phone}',
      if (InvoiceIssuer.email.isNotEmpty) 'Email: ${InvoiceIssuer.email}',
      if (InvoiceIssuer.website.isNotEmpty) InvoiceIssuer.website,
      if (InvoiceIssuer.taxId.isNotEmpty) 'BIN: ${InvoiceIssuer.taxId}',
    ];
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Image(logo, height: 34),
              pw.SizedBox(height: 10),
              pw.Text(InvoiceIssuer.name, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: _ink)),
              for (final line in sellerLines)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 2),
                  child: pw.Text(line, style: const pw.TextStyle(fontSize: 8.5, color: _muted)),
                ),
            ],
          ),
        ),
        pw.SizedBox(width: 20),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              'INVOICE',
              style: pw.TextStyle(fontSize: 30, fontWeight: pw.FontWeight.bold, color: _ink, letterSpacing: 3),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              '# ${invoice.displayNumber}',
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: _orange),
            ),
            pw.SizedBox(height: 10),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: pw.BoxDecoration(
                color: stamp.tint,
                // Keep the radius under half the pill's height (larger
                // radii draw broken corners in PDF viewers).
                borderRadius: pw.BorderRadius.circular(5),
                border: pw.Border.all(color: stamp.color, width: 0.8),
              ),
              child: pw.Text(
                invoice.displayStatus.toUpperCase(),
                style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: stamp.color, letterSpacing: 1),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Grey band with the dates and references.
  static pw.Widget _metaBand(InvoiceDetailModel invoice, _Stamp stamp) {
    final cells = <(String, String)>[
      ('Invoice date', invoice.issuedDateLabel),
      if (invoice.dueDateLabel != '—') ('Due date', invoice.dueDateLabel),
      if (invoice.paidDateLabel != '—') ('Paid on', invoice.paidDateLabel) else ('Status', invoice.displayStatus),
      if (invoice.displayPaymentReference != '—') ('Payment reference', invoice.displayPaymentReference),
    ];
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: pw.BoxDecoration(
        color: _band,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: _line, width: 0.6),
      ),
      child: pw.Row(
        children: [
          for (var i = 0; i < cells.length; i++) ...[
            if (i > 0) pw.Container(width: 0.6, height: 26, color: _line, margin: const pw.EdgeInsets.symmetric(horizontal: 12)),
            pw.Expanded(child: _labelValue(cells[i].$1, cells[i].$2)),
          ],
        ],
      ),
    );
  }

  static pw.Widget _labelValue(String label, String value) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label.toUpperCase(), style: const pw.TextStyle(fontSize: 7, color: _muted, letterSpacing: 0.8)),
          pw.SizedBox(height: 3),
          pw.Text(value, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: _ink)),
        ],
      );

  static pw.Widget _parties(InvoiceDetailModel invoice, {String? billToName, String? billToEmail}) {
    pw.Widget box(String title, List<pw.Widget> children) => pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            borderRadius: pw.BorderRadius.circular(8),
            border: pw.Border.all(color: _line, width: 0.6),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(title, style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: _orange, letterSpacing: 1)),
              pw.SizedBox(height: 6),
              ...children,
            ],
          ),
        );
    pw.Widget detail(String label, String value) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 3),
          child: pw.Row(
            children: [
              pw.SizedBox(width: 62, child: pw.Text(label, style: const pw.TextStyle(fontSize: 8.5, color: _muted))),
              pw.Expanded(child: pw.Text(value, style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: _ink))),
            ],
          ),
        );

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: box('BILLED TO', [
            pw.Text(billToName ?? '—', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: _ink)),
            if (billToEmail != null && billToEmail.isNotEmpty)
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 3),
                child: pw.Text(billToEmail, style: const pw.TextStyle(fontSize: 8.5, color: _muted)),
              ),
          ]),
        ),
        pw.SizedBox(width: 14),
        pw.Expanded(
          child: box('INVOICE DETAILS', [
            if (invoice.displayPurpose != '—') detail('Purpose', invoice.displayPurpose),
            if (invoice.orderReference != null && invoice.orderReference!.isNotEmpty) detail('Order', invoice.orderReference!),
            detail('Currency', invoice.currency),
          ]),
        ),
      ],
    );
  }

  static pw.Widget _itemsTable(InvoiceDetailModel invoice) {
    // An invoice always shows at least one line.
    final lines = invoice.items.isNotEmpty
        ? invoice.items
        : [
            InvoiceDetailLineModel(
              description: invoice.displayPurpose != '—' ? invoice.displayPurpose : 'Invoice ${invoice.displayNumber}',
              quantity: '1',
              rate: invoice.displayTotal,
              amount: invoice.displayTotal,
            ),
          ];

    pw.Widget cell(String text, {pw.TextAlign align = pw.TextAlign.left, pw.TextStyle? style}) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: pw.Text(text, textAlign: align, style: style ?? const pw.TextStyle(fontSize: 9, color: _ink)),
        );
    final head = pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.white, letterSpacing: 0.8);

    return pw.Table(
      columnWidths: const {
        0: pw.FixedColumnWidth(26),
        1: pw.FlexColumnWidth(5),
        2: pw.FlexColumnWidth(1.2),
        3: pw.FlexColumnWidth(2),
        4: pw.FlexColumnWidth(2.2),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _headerRow),
          children: [
            cell('#', style: head),
            cell('DESCRIPTION', style: head),
            cell('QTY', align: pw.TextAlign.center, style: head),
            cell('UNIT PRICE', align: pw.TextAlign.right, style: head),
            cell('AMOUNT', align: pw.TextAlign.right, style: head),
          ],
        ),
        for (var i = 0; i < lines.length; i++)
          pw.TableRow(
            decoration: pw.BoxDecoration(
              color: i.isOdd ? _band : null,
              border: const pw.Border(bottom: pw.BorderSide(color: _line, width: 0.5)),
            ),
            children: [
              cell('${i + 1}', style: const pw.TextStyle(fontSize: 9, color: _muted)),
              cell(
                lines[i].description ?? 'Invoice item',
                style: pw.TextStyle(
                  fontSize: 9,
                  color: lines[i].isDeduction ? _green : _ink,
                  fontWeight: lines[i].isDeduction ? null : pw.FontWeight.bold,
                ),
              ),
              cell(lines[i].quantity ?? '—', align: pw.TextAlign.center),
              cell(lines[i].rate ?? '—', align: pw.TextAlign.right),
              cell(
                _signed(lines[i]),
                align: pw.TextAlign.right,
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                  color: lines[i].isDeduction ? _green : _ink,
                ),
              ),
            ],
          ),
      ],
    );
  }

  /// A deduction's amount with a minus sign ("−৳20.00").
  static String _signed(InvoiceDetailLineModel line) {
    final amount = line.amount ?? '—';
    if (!line.isDeduction || amount == '—') return amount;
    return '−${amount.replaceFirst(RegExp(r'^[-−]'), '')}';
  }

  /// Amount in words and the stamp on the left, totals on the right.
  static pw.Widget _summary(InvoiceDetailModel invoice, _Stamp stamp) {
    final words = invoice.amountInWords;
    pw.Widget row(String label, String value, {String? note, bool strong = false, PdfColor? color}) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(label, style: pw.TextStyle(fontSize: 9, color: color ?? _muted, fontWeight: strong ? pw.FontWeight.bold : null)),
                    if (note != null) pw.Text(note, style: const pw.TextStyle(fontSize: 7, color: _muted)),
                  ],
                ),
              ),
              pw.Text(value, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: color ?? _ink)),
            ],
          ),
        );

    final paid = stamp == _Stamp.paid;
    final totals = pw.Container(
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: _line, width: 0.6),
      ),
      child: pw.Column(
        children: [
          pw.SizedBox(height: 4),
          if (invoice.displaySubtotal != '—') row('Subtotal', invoice.displaySubtotal),
          for (final tax in invoice.taxes)
            row(tax.displayLabel, tax.amount ?? '—', note: tax.net == null ? null : 'on ${tax.net}'),
          pw.Container(
            margin: const pw.EdgeInsets.only(top: 4),
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            color: _orange,
            child: pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text('TOTAL', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.white, letterSpacing: 1)),
                ),
                pw.Text(invoice.displayTotal, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
              ],
            ),
          ),
          if (paid) ...[
            row('Amount paid', invoice.displayTotal, color: _green),
            row('Balance due', invoice.zeroAmountText, strong: true),
          ] else
            row('Amount due', invoice.displayTotal, strong: true, color: _ink),
          pw.SizedBox(height: 4),
        ],
      ),
    );

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (words != null) ...[
                pw.Text('AMOUNT IN WORDS', style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: _orange, letterSpacing: 1)),
                pw.SizedBox(height: 4),
                pw.Text(words, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: _ink)),
                pw.SizedBox(height: 18),
              ],
              pw.Padding(padding: const pw.EdgeInsets.only(left: 18), child: _stamp(invoice, stamp)),
            ],
          ),
        ),
        pw.SizedBox(width: 20),
        pw.SizedBox(width: 230, child: totals),
      ],
    );
  }

  /// Tilted rubber-stamp style mark: PAID (with the date) or UNPAID.
  static pw.Widget _stamp(InvoiceDetailModel invoice, _Stamp stamp) {
    final date = stamp == _Stamp.paid && invoice.paidDateLabel != '—' ? invoice.paidDateLabel : null;
    return pw.Transform.rotate(
      angle: 0.18,
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: pw.BoxDecoration(
          borderRadius: pw.BorderRadius.circular(6),
          border: pw.Border.all(color: stamp.color, width: 2.2),
        ),
        child: pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          children: [
            pw.Text(stamp.label, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: stamp.color, letterSpacing: 3)),
            if (date != null) pw.Text(date, style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: stamp.color)),
          ],
        ),
      ),
    );
  }

  /// Notes on the left, a QR code with the invoice reference on the right.
  static pw.Widget _notes(InvoiceDetailModel invoice, _Stamp stamp) {
    final qr = [
      'Invoice: ${invoice.displayNumber}',
      'Issued by: ${InvoiceIssuer.name}',
      'Date: ${invoice.issuedDateLabel}',
      'Total: ${invoice.displayTotal}',
      'Status: ${invoice.displayStatus}',
      if (invoice.displayPaymentReference != '—') 'Payment ref: ${invoice.displayPaymentReference}',
    ].join('\n');
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 14),
      decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: _line, width: 0.6))),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Thank you for your business!', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: _ink)),
                pw.SizedBox(height: 6),
                pw.Text(
                  stamp == _Stamp.paid
                      ? 'This invoice has been paid in full. Keep it for your records.'
                      : 'Please pay the amount due by the due date. Quote the invoice number with your payment.',
                  style: const pw.TextStyle(fontSize: 8.5, color: _muted, lineSpacing: 2),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'All amounts are in ${invoice.currency == 'BDT' ? 'Bangladeshi Taka (BDT)' : invoice.currency}.',
                  style: const pw.TextStyle(fontSize: 8.5, color: _muted),
                ),
              ],
            ),
          ),
          pw.SizedBox(width: 20),
          pw.Column(
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(4),
                decoration: pw.BoxDecoration(
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(color: _line, width: 0.6),
                ),
                child: pw.BarcodeWidget(barcode: pw.Barcode.qrCode(), data: qr, width: 66, height: 66, color: _ink),
              ),
              pw.SizedBox(height: 4),
              pw.Text('Invoice reference', style: const pw.TextStyle(fontSize: 7, color: _muted)),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _footer(pw.Context context) => pw.Column(
        children: [
          pw.Container(height: 0.6, color: _line, margin: const pw.EdgeInsets.only(bottom: 6)),
          pw.Row(
            children: [
              pw.Expanded(
                child: pw.Text(
                  [
                    '${InvoiceIssuer.name}  ·  Computer-generated invoice; no signature required.',
                    if (InvoiceIssuer.contactLine.isNotEmpty) InvoiceIssuer.contactLine,
                  ].join('   ·   '),
                  style: const pw.TextStyle(fontSize: 7.5, color: _muted),
                ),
              ),
              pw.Text('Page ${context.pageNumber} of ${context.pagesCount}', style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
            ],
          ),
        ],
      );

  /// The signed-in account (name and email saved at sign-in), used as the
  /// billed-to party when the invoice has no customer name. Null if unknown.
  static ({String? name, String? email})? _accountHolder() {
    try {
      final name = appData.read(KkName)?.toString().trim();
      final email = appData.read(KkUserEmail)?.toString().trim();
      if ((name == null || name.isEmpty) && (email == null || email.isEmpty)) return null;
      return (name: name == null || name.isEmpty ? null : name, email: email == null || email.isEmpty ? null : email);
    } catch (_) {
      return null; // Storage not ready (e.g. in tests).
    }
  }

  static const _downloadsChannel = MethodChannel('bbnij/downloads');
  static const _pdfMime = 'application/pdf';

  /// Saves the invoice PDF to the phone's storage:
  /// * Android: public `Download/BBNIJ` folder (shows in Files / Downloads).
  /// * iOS: the app's Documents folder (Files app → On My iPhone → bbnij).
  static Future<SavedInvoicePdf> saveToDevice(InvoiceDetailModel invoice) async {
    final bytes = await generate(invoice);
    final name = fileName(invoice);

    if (Platform.isAndroid) {
      try {
        final result = await _downloadsChannel.invokeMapMethod<String, String>(
          'saveToDownloads',
          {'bytes': bytes, 'fileName': name, 'mimeType': _pdfMime},
        );
        if (result == null) throw const FileSystemException('No result from storage');
        return SavedInvoicePdf(
          location: result['path'] ?? 'Download/BBNIJ/$name',
          uri: result['uri'],
          bytes: bytes,
          fileName: name,
        );
      } on PlatformException catch (error) {
        if (error.code == 'permission_denied') {
          throw const InvoiceDownloadException(
            'Storage permission denied. Allow it in Settings to download invoices.',
          );
        }
        throw InvoiceDownloadException(error.message ?? 'Could not save the invoice');
      }
    }

    final file = await _writeFile(
      await getApplicationDocumentsDirectory(),
      name,
      bytes,
    );
    return SavedInvoicePdf(
      location: Platform.isIOS ? 'Files › On My iPhone › bbnij › $name' : file.path,
      filePath: file.path,
      bytes: bytes,
      fileName: name,
    );
  }

  /// Opens a saved PDF in the phone's PDF viewer. On iOS (or if no viewer is
  /// installed) it falls back to the share sheet.
  static Future<void> openSaved(SavedInvoicePdf saved) async {
    if (Platform.isAndroid && saved.uri != null) {
      final opened = await _downloadsChannel.invokeMethod<bool>('openFile', {
        'uri': saved.uri,
        'mimeType': _pdfMime,
      });
      if (opened == true) return;
    }
    await Printing.sharePdf(bytes: saved.bytes, filename: saved.fileName);
  }

  static Future<File> _writeFile(
    Directory directory,
    String name,
    Uint8List bytes,
  ) async {
    await directory.create(recursive: true);
    return File('${directory.path}/$name').writeAsBytes(bytes, flush: true);
  }
}

class SavedInvoicePdf {
  /// Human-readable place where the file was saved.
  final String location;

  /// Android content URI used to open the file.
  final String? uri;
  final String? filePath;
  final Uint8List bytes;
  final String fileName;

  const SavedInvoicePdf({
    required this.location,
    required this.bytes,
    required this.fileName,
    this.uri,
    this.filePath,
  });
}

class InvoiceDownloadException implements Exception {
  final String message;

  const InvoiceDownloadException(this.message);

  @override
  String toString() => message;
}

/// The stamp and status colours by payment state.
enum _Stamp {
  paid('PAID', PdfColor.fromInt(0xFF059669), PdfColor.fromInt(0xFFE7F7F1)),
  refunded('REFUNDED', PdfColor.fromInt(0xFF2563EB), PdfColor.fromInt(0xFFEAF1FE)),
  cancelled('CANCELLED', PdfColor.fromInt(0xFF64748B), PdfColor.fromInt(0xFFF1F5F9)),
  unpaid('UNPAID', PdfColor.fromInt(0xFFDC2626), PdfColor.fromInt(0xFFFDECEC));

  final String label;
  final PdfColor color;
  final PdfColor tint;

  const _Stamp(this.label, this.color, this.tint);

  static _Stamp of(InvoiceDetailModel invoice) {
    if (invoice.isPaid == true) return paid;
    return switch (PaymentStatus.fromBackend(invoice.paymentStatus)) {
      PaymentStatus.paid => paid,
      PaymentStatus.refunded || PaymentStatus.partiallyRefunded => refunded,
      PaymentStatus.cancelled => cancelled,
      _ => unpaid,
    };
  }
}
