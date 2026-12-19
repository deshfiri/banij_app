import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../constants/color.dart';
import '../../controllers/receipt_preview_controller.dart';

/// "Download to Internal Storage" pinned under the receipt preview; shows a
/// spinner and "Saving…" while the file is written.
class ReceiptPreviewDownloadBar extends StatelessWidget {
  final VoidCallback onDownload;

  const ReceiptPreviewDownloadBar({super.key, required this.onDownload});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ReceiptPreviewController>();
    final t = controller.t;
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 20.h),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        border: Border(
          top: BorderSide(color: AppColorsTheme.borderColor(context)),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48.h,
        child: ElevatedButton.icon(
          onPressed: controller.isDownloading ? null : onDownload,
          icon: controller.isDownloading
              ? SizedBox(
                  width: 18.w,
                  height: 18.h,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Icon(Icons.download_rounded, size: 18.sp),
          label: Text(
            controller.isDownloading ? t('downloading') : t('download'),
            style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryOrange,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            elevation: 0,
          ),
        ),
      ),
    );
  }
}
