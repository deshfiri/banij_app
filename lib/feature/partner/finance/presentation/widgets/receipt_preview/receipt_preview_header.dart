import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../controllers/receipt_preview_controller.dart';

/// Top of the receipt preview: icon, title and kind, the EN / বাংলা
/// switch, a round download button and close.
class ReceiptPreviewHeader extends StatelessWidget {
  final VoidCallback onDownload;

  const ReceiptPreviewHeader({super.key, required this.onDownload});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ReceiptPreviewController>();
    final document = controller.document;
    final t = controller.t;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: primaryOrange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    document.isInvoice
                        ? Icons.receipt_long_rounded
                        : Icons.payments_rounded,
                    color: primaryOrange,
                    size: 18.sp,
                  ),
                ),
                UIHelper.horizontalSpace(8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('preview_title'),
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColorsTheme.textMainColor(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        document.isInvoice
                            ? t('invoice_type')
                            : t('receipt_type'),
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColorsTheme.textMutedColor(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              // Language Toggle Button (EN / বাংলা)
              GestureDetector(
                onTap: controller.toggleLanguage,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: primaryOrange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: primaryOrange.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    controller.isBengali ? 'EN' : 'বাংলা',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w900,
                      color: primaryOrange,
                    ),
                  ),
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              // Download Icon Button
              IconButton(
                onPressed: controller.isDownloading ? null : onDownload,
                icon: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: primaryOrange,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.download_rounded,
                    size: 18.sp,
                    color: Colors.white,
                  ),
                ),
              ),
              // Close Button
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: AppColorsTheme.cardBg(context),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColorsTheme.borderColor(context),
                    ),
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18.sp,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
