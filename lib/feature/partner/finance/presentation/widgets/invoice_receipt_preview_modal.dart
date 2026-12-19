import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../controllers/receipt_preview_controller.dart';
import 'finance_shared/finance_widgets.dart';
import 'receipt_preview/invoice_preview_layout.dart';
import 'receipt_preview/money_receipt_layout.dart';
import 'receipt_preview/receipt_preview_download_bar.dart';
import 'receipt_preview/receipt_preview_header.dart';

/// Tall sheet previewing a receipt as a printed money receipt (or, with
/// [isInvoice], a tabular invoice), with its own EN / বাংলা switch and a
/// button that saves a text copy to the phone. Pass a [controller] to drive
/// it from outside (tests); otherwise it creates one from the fields.
class InvoiceReceiptPreviewModal extends StatelessWidget {
  final String title; // 'Invoice' or 'Receipt'
  final String docNo; // e.g. INV-2026-0841 or REC-9942
  final String clientOrGateway; // Client Name or Payment Gateway
  final String date;
  final String dueDateOrTime;
  final String amount;
  final String status; // PAID, PENDING, OVERDUE, VERIFIED
  final bool isInvoice;
  final ReceiptPreviewController? controller;

  const InvoiceReceiptPreviewModal({
    super.key,
    required this.title,
    required this.docNo,
    required this.clientOrGateway,
    required this.date,
    required this.dueDateOrTime,
    required this.amount,
    required this.status,
    required this.isInvoice,
    this.controller,
  });

  static void show(
    BuildContext context, {
    required String title,
    required String docNo,
    required String clientOrGateway,
    required String date,
    required String dueDateOrTime,
    required String amount,
    required String status,
    required bool isInvoice,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => InvoiceReceiptPreviewModal(
        title: title,
        docNo: docNo,
        clientOrGateway: clientOrGateway,
        date: date,
        dueDateOrTime: dueDateOrTime,
        amount: amount,
        status: status,
        isInvoice: isInvoice,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _ReceiptPreviewView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => ReceiptPreviewController(
        ReceiptPreviewDocument(
          title: title,
          docNo: docNo,
          clientOrGateway: clientOrGateway,
          date: date,
          dueDateOrTime: dueDateOrTime,
          amount: amount,
          status: status,
          isInvoice: isInvoice,
        ),
      ),
      child: const _ReceiptPreviewView(),
    );
  }
}

/// The sheet: handle, header, the document and the download bar.
class _ReceiptPreviewView extends StatelessWidget {
  const _ReceiptPreviewView();

  @override
  Widget build(BuildContext context) {
    final isInvoice = context.select<ReceiptPreviewController, bool>(
      (c) => c.document.isInvoice,
    );

    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: BoxDecoration(
        color: AppColorsTheme.background(context),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28.r),
          topRight: Radius.circular(28.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 25.r,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        children: [
          UIHelper.verticalSpace(10.h),
          const FinanceDragHandle(),
          UIHelper.verticalSpace(8.h),
          ReceiptPreviewHeader(onDownload: () => _download(context)),
          UIHelper.verticalSpace(8.h),
          Divider(color: AppColorsTheme.borderColor(context)),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: isInvoice
                  ? const InvoicePreviewLayout()
                  : const MoneyReceiptLayout(),
            ),
          ),
          ReceiptPreviewDownloadBar(onDownload: () => _download(context)),
        ],
      ),
    );
  }

  /// Saves the text copy, then closes the sheet and says where it went, or
  /// says why it failed and stays open.
  static Future<void> _download(BuildContext context) async {
    final controller = context.read<ReceiptPreviewController>();
    try {
      final file = await controller.saveToPhone();
      if (!context.mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'receipt_saved_to_phone'.trParams({'path': file.path}),
                  style: TextStyle(fontSize: 11.sp),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF10B981),
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('receipt_download_failed'.trParams({'error': '$e'})),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
