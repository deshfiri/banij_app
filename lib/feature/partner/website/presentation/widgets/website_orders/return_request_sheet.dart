import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../../common_widget/gradient_button.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/website_order_models.dart';
import '../../controllers/return_request_controller.dart';
import 'order_ui.dart';
import 'return_line_stepper.dart';

/// Bottom sheet to ask for a return for the customer: a reason, how many of
/// each returnable line go back (up to what `returnable.lines` allows), and
/// an optional note. [onSubmit] sends it and returns null or the server's
/// message; the sheet closes with true once it succeeds. Pass a
/// [controller] to drive it from outside (tests); otherwise it creates one
/// for [order].
class ReturnRequestSheet extends StatelessWidget {
  final WebsiteOrderDetail order;

  /// Reused on a retry, so a retry is the same request.
  final String idempotencyKey;
  final Future<String?> Function(ReturnRequestInput input) onSubmit;
  final ReturnRequestController? controller;

  const ReturnRequestSheet({
    super.key,
    required this.order,
    required this.idempotencyKey,
    required this.onSubmit,
    this.controller,
  });

  static Future<bool> show(
    BuildContext context, {
    required WebsiteOrderDetail order,
    required String idempotencyKey,
    required Future<String?> Function(ReturnRequestInput input) onSubmit,
  }) async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReturnRequestSheet(order: order, idempotencyKey: idempotencyKey, onSubmit: onSubmit),
    );
    return done == true;
  }

  @override
  Widget build(BuildContext context) {
    const view = _ReturnRequestView();
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(value: controller, child: view);
    }
    return ChangeNotifierProvider(
      create: (_) => ReturnRequestController(order: order, idempotencyKey: idempotencyKey, onSubmit: onSubmit),
      child: view,
    );
  }
}

/// The sheet's content, rebuilt as the reason, quantities or sending state
/// change.
class _ReturnRequestView extends StatelessWidget {
  const _ReturnRequestView();

  /// Sends the request through the controller; closes with true once it
  /// succeeds.
  Future<void> _submit(BuildContext context) async {
    final sent = await context.read<ReturnRequestController>().submit();
    if (!sent || !context.mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ReturnRequestController>();
    final order = controller.order;
    final lines = controller.lines;
    final error = controller.error;
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    final complete = controller.isComplete;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
        decoration: BoxDecoration(
          color: AppColorsTheme.cardBg(context),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColorsTheme.borderColor(context),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                UIHelper.verticalSpace(14.h),
                Text(
                  'Request a return'.tr,
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900, color: main),
                ),
                UIHelper.verticalSpace(4.h),
                Text(
                  '${'Order'.tr} #${order.summary.reference} · ${'Asked for on the customer\'s behalf.'.tr}',
                  style: TextStyle(fontSize: 12.sp, color: muted),
                ),
                UIHelper.verticalSpace(18.h),
                _Label('Why is it coming back?'.tr),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    for (final reason in order.reasons)
                      ChoiceChip(
                        avatar: Icon(
                          OrderUi.reasonIcon(reason),
                          size: 16.sp,
                          color: controller.reason == reason ? Colors.white : primaryOrange,
                        ),
                        label: Text(OrderUi.reason(reason)),
                        selected: controller.reason == reason,
                        showCheckmark: false,
                        selectedColor: primaryOrange,
                        backgroundColor: AppColorsTheme.innerCardBg(context),
                        side: BorderSide(
                          color: controller.reason == reason ? primaryOrange : AppColorsTheme.borderColor(context),
                        ),
                        shape: const StadiumBorder(),
                        labelStyle: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                          color: controller.reason == reason ? Colors.white : main,
                        ),
                        onSelected: (_) => controller.selectReason(reason),
                      ),
                  ],
                ),
                UIHelper.verticalSpace(18.h),
                _Label('What is coming back?'.tr),
                Container(
                  decoration: BoxDecoration(
                    color: AppColorsTheme.innerCardBg(context),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: AppColorsTheme.borderColor(context)),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < lines.length; i++) ...[
                        if (i > 0) Divider(height: 1, color: AppColorsTheme.borderColor(context)),
                        ReturnLineStepper(
                          line: lines[i],
                          value: controller.quantityOf(lines[i].sku),
                          onChanged: (v) => controller.setQuantity(lines[i].sku, v),
                        ),
                      ],
                    ],
                  ),
                ),
                UIHelper.verticalSpace(18.h),
                _Label('Note (optional)'.tr),
                TextField(
                  controller: controller.note,
                  maxLines: 3,
                  maxLength: 2000,
                  style: TextStyle(fontSize: 13.5.sp, color: main),
                  decoration: InputDecoration(
                    hintText: 'Anything the warehouse should know'.tr,
                    hintStyle: TextStyle(fontSize: 13.sp, color: muted),
                    filled: true,
                    fillColor: AppColorsTheme.inputFill(context),
                    counterStyle: TextStyle(fontSize: 10.5.sp, color: muted),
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
                if (error != null) ...[
                  UIHelper.verticalSpace(8.h),
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: errorRed.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: errorRed.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline_rounded, size: 16.sp, color: errorRed),
                        UIHelper.horizontalSpace(8.w),
                        Expanded(
                          child: Text(
                            error,
                            style: TextStyle(fontSize: 12.sp, color: errorRed),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                UIHelper.verticalSpace(14.h),
                Opacity(
                  opacity: complete ? 1 : 0.5,
                  child: GradientButton(
                    label: 'Send return request'.tr,
                    height: 50.h,
                    isLoading: controller.isSending,
                    onPressed: complete ? () => _submit(context) : () {},
                  ),
                ),
                if (!complete) ...[
                  UIHelper.verticalSpace(6.h),
                  Text(
                    'Choose a reason and at least one item.'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.sp, color: muted),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 8.h),
    child: Text(
      text,
      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
    ),
  );
}
