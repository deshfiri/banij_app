import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';

/// What the supplier is shown after a stock update.
abstract final class SupplierStockDialogs {
  /// "Update sent" with a Done button.
  static Future<void> showSubmitSuccess(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColorsTheme.cardBg(dialogContext),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        icon: Icon(
          Icons.check_circle_rounded,
          color: successGreen,
          size: 46.sp,
        ),
        title: Text(
          'supplier_stock_success_title'.tr,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColorsTheme.textMainColor(dialogContext),
            fontSize: 17.sp,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          'supplier_stock_submit_success'.tr,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColorsTheme.textMutedColor(dialogContext),
            fontSize: 13.sp,
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: FilledButton.styleFrom(
              backgroundColor: primaryOrange,
              foregroundColor: Colors.white,
            ),
            child: Text('supplier_stock_dialog_done'.tr),
          ),
        ],
      ),
    );
  }
}
