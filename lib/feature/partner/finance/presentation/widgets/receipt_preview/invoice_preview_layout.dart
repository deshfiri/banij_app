import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../constants/image_const.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../controllers/receipt_preview_controller.dart';
import '../finance_shared/finance_widgets.dart';

/// The preview drawn as a tabular invoice: logo and status, issuer and
/// invoice meta, billed-to, line items and totals. Shown when the sheet is
/// opened with `isInvoice: true` (invoice rows open the details page
/// instead, so nothing opens it today).
class InvoicePreviewLayout extends StatelessWidget {
  const InvoicePreviewLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ReceiptPreviewController>();
    final document = controller.document;
    final t = controller.t;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = financeStatusColor(document.status);
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: primaryOrange.withValues(alpha: 0.3),
          width: 1.5.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
            blurRadius: 16.r,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Invoice Header Banner (Orange Accent Card)
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: primaryOrange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: primaryOrange.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Image.asset(
                      isDark ? whiteLogo : logo,
                      width: 80.w,
                      height: 28.h,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    document.status,
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w900,
                      color: statusColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          UIHelper.verticalSpace(14.h),

          // Issuer & Invoice Meta Info Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Issuer Card
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: AppColorsTheme.innerCardBg(context),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('issuer_heading'),
                        style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.w900, color: primaryOrange),
                      ),
                      UIHelper.verticalSpace(2.h),
                      Text(
                        t('company_name'),
                        style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.bold, color: AppColorsTheme.textMainColor(context)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        t('company_address'),
                        style: TextStyle(fontSize: 9.5.sp, color: AppColorsTheme.textMutedColor(context)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              UIHelper.horizontalSpace(10.w),
              // Meta Card
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: AppColorsTheme.innerCardBg(context),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'INVOICE META',
                        style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.w900, color: primaryOrange),
                      ),
                      UIHelper.verticalSpace(2.h),
                      Text(
                        '# ${document.docNo}',
                        style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.bold, color: AppColorsTheme.textMainColor(context)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Date: ${document.date}',
                        style: TextStyle(fontSize: 9.5.sp, color: AppColorsTheme.textMutedColor(context)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(12.h),

          // Client / Billed To Card
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: AppColorsTheme.innerCardBg(context),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('customer_heading'),
                  style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.w900, color: primaryOrange),
                ),
                UIHelper.verticalSpace(2.h),
                Text(
                  document.clientOrGateway,
                  style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.bold, color: AppColorsTheme.textMainColor(context)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          UIHelper.verticalSpace(14.h),

          // Itemized Table Header
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: primaryOrange,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              children: [
                Expanded(flex: 5, child: Text(t('desc'), style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold, color: Colors.white))),
                Expanded(flex: 2, child: Text(t('qty'), textAlign: TextAlign.center, style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold, color: Colors.white))),
                Expanded(flex: 2, child: Text(t('rate'), textAlign: TextAlign.right, style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold, color: Colors.white))),
                Expanded(flex: 3, child: Text(t('amount_col'), textAlign: TextAlign.right, style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold, color: Colors.white))),
              ],
            ),
          ),
          UIHelper.verticalSpace(4.h),
          InvoicePreviewTableRow(t('item_1'), '1 Unit', document.amount, document.amount, isAlternate: false),
          InvoicePreviewTableRow(t('item_2'), '5 Hrs', '৳ 1,500.00', '৳ 7,500.00', isAlternate: true),
          UIHelper.verticalSpace(14.h),

          // Summary Card
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColorsTheme.innerCardBg(context),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColorsTheme.borderColor(context)),
            ),
            child: Column(
              children: [
                InvoicePreviewSummaryRow(t('subtotal'), document.amount),
                InvoicePreviewSummaryRow(t('taxable'), '৳ 5,200.00'),
                InvoicePreviewSummaryRow(t('tax_rate'), '6.25%'),
                InvoicePreviewSummaryRow(t('tax_due'), '৳ 325.00'),
                Divider(color: AppColorsTheme.borderColor(context), height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t('total_due'),
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w900, color: primaryOrange),
                    ),
                    Text(
                      document.amount,
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w900, color: primaryOrange),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One line-item row; [isAlternate] rows are shaded.
class InvoicePreviewTableRow extends StatelessWidget {
  final String desc;
  final String qty;
  final String rate;
  final String amount;
  final bool isAlternate;

  const InvoicePreviewTableRow(
    this.desc,
    this.qty,
    this.rate,
    this.amount, {
    super.key,
    required this.isAlternate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isAlternate ? AppColorsTheme.innerCardBg(context).withValues(alpha: 0.5) : Colors.transparent,
        borderRadius: BorderRadius.circular(6.r),
        border: Border(bottom: BorderSide(color: AppColorsTheme.borderColor(context).withValues(alpha: 0.4))),
      ),
      child: Row(
        children: [
          Expanded(flex: 5, child: Text(desc, style: TextStyle(fontSize: 10.sp, color: AppColorsTheme.textMainColor(context)), maxLines: 1, overflow: TextOverflow.ellipsis)),
          Expanded(flex: 2, child: Text(qty, textAlign: TextAlign.center, style: TextStyle(fontSize: 10.sp, color: AppColorsTheme.textMutedColor(context)), maxLines: 1, overflow: TextOverflow.ellipsis)),
          Expanded(flex: 2, child: Text(rate, textAlign: TextAlign.right, style: TextStyle(fontSize: 10.sp, color: AppColorsTheme.textMutedColor(context)), maxLines: 1, overflow: TextOverflow.ellipsis)),
          Expanded(flex: 3, child: Text(amount, textAlign: TextAlign.right, style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: AppColorsTheme.textMainColor(context)), maxLines: 1, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}

/// Label on the left, value on the right, in the totals box.
class InvoicePreviewSummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const InvoicePreviewSummaryRow(this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 10.sp, color: AppColorsTheme.textMutedColor(context)), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(value, style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w600, color: AppColorsTheme.textMainColor(context)), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
