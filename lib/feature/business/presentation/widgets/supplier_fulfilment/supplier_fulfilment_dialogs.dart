import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/toast.dart';
import '../../../../../helpers/ui_helpers.dart';

/// What the supplier is asked before a fulfilment move is sent.
abstract final class SupplierFulfilmentDialogs {
  /// "Mark as ready?" with Cancel / [confirmLabel]; true when confirmed.
  static Future<bool> confirmMove(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColorsTheme.cardBg(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
        title: Text(
          title,
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
        ),
        content: message.isEmpty
            ? null
            : Text(
                message,
                style: TextStyle(fontSize: 13.sp, height: 1.4, color: AppColorsTheme.textMutedColor(context)),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel'.tr, style: TextStyle(color: AppColorsTheme.textMutedColor(context))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(confirmLabel, style: const TextStyle(color: primaryOrange, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  /// Why the commitment is declined (required); null when cancelled.
  static Future<String?> askDeclineReason(BuildContext context) =>
      showDialog<String>(context: context, builder: (_) => const _DeclineReasonDialog());

  /// The date, then the time, the goods will be ready. Null when cancelled,
  /// or when the time chosen is not in the future.
  static Future<DateTime?> pickExpectedReady(BuildContext context, {DateTime? initial}) async {
    final now = DateTime.now();
    final start = initial != null && initial.isAfter(now) ? initial.toLocal() : now.add(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2, now.month, now.day),
      helpText: 'supplier_fulfilment_ready_by_help'.tr,
    );
    if (date == null || !context.mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start),
      helpText: 'supplier_fulfilment_ready_by_help'.tr,
    );
    if (time == null) return null;
    final picked = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (!picked.isAfter(DateTime.now())) {
      ToastUtil.showErrorMessage('supplier_fulfilment_ready_by_future'.tr);
      return null;
    }
    return picked;
  }
}

class _DeclineReasonDialog extends StatefulWidget {
  const _DeclineReasonDialog();

  @override
  State<_DeclineReasonDialog> createState() => _DeclineReasonDialogState();
}

class _DeclineReasonDialogState extends State<_DeclineReasonDialog> {
  final _reason = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _reason.text.trim();
    if (reason.isEmpty) {
      setState(() => _error = 'supplier_fulfilment_decline_required'.tr);
      return;
    }
    Navigator.pop(context, reason);
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);

    return AlertDialog(
      backgroundColor: AppColorsTheme.cardBg(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
      title: Text(
        'supplier_fulfilment_decline_title'.tr,
        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('supplier_fulfilment_decline_msg'.tr, style: TextStyle(fontSize: 13.sp, height: 1.4, color: muted)),
            UIHelper.verticalSpace(12.h),
            TextField(
              controller: _reason,
              autofocus: true,
              minLines: 2,
              maxLines: 4,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              style: TextStyle(fontSize: 13.5.sp, color: AppColorsTheme.textMainColor(context)),
              decoration: InputDecoration(
                hintText: 'supplier_fulfilment_decline_hint'.tr,
                errorText: _error,
                filled: true,
                fillColor: AppColorsTheme.inputFill(context),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: AppColorsTheme.borderColor(context)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: primaryOrange, width: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'.tr, style: TextStyle(color: muted)),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(
            'supplier_fulfilment_action_decline'.tr,
            style: const TextStyle(color: errorRed, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
