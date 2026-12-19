import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/toast.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../model/supplier_stock_model.dart';
import 'supplier_stock_dialogs.dart';
import 'supplier_stock_status_badge.dart';
import 'supplier_stock_update_row.dart';

/// One offer on the Stock screen: product, variant and pending badge, the
/// current quantity, the new-quantity and note form with its submit button,
/// and the last three updates. A valid form goes to [onSubmit]; on success
/// the form clears and a dialog confirms, on failure a toast says why.
///
/// Stateful only to own the form key and the two text fields' controllers
/// for as long as the card is shown; it never rebuilds itself.
class SupplierStockOfferCard extends StatefulWidget {
  final SupplierStockOfferModel offer;
  final bool isSubmitting;
  final Future<void> Function(int quantity, String note) onSubmit;

  const SupplierStockOfferCard({
    super.key,
    required this.offer,
    required this.isSubmitting,
    required this.onSubmit,
  });

  @override
  State<SupplierStockOfferCard> createState() => _SupplierStockOfferCardState();
}

class _SupplierStockOfferCardState extends State<SupplierStockOfferCard> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;
    try {
      await widget.onSubmit(
        int.parse(_quantityController.text.trim()),
        _noteController.text.trim(),
      );
      if (!mounted) return;
      _quantityController.clear();
      _noteController.clear();
      await SupplierStockDialogs.showSubmitSuccess(context);
    } catch (error) {
      if (!mounted) return;
      ToastUtil.showErrorMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    final mainText = AppColorsTheme.textMainColor(context);
    final mutedText = AppColorsTheme.textMutedColor(context);
    final border = AppColorsTheme.borderColor(context);

    return Container(
      decoration: DashboardCardDecoration.of(context, radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 12.w, 14.h),
            child: Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: primaryOrange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: primaryOrange,
                  ),
                ),
                UIHelper.horizontalSpace(11.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.productName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: mainText,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (offer.variant?.isNotEmpty == true) ...[
                        UIHelper.verticalSpace(3.h),
                        Text(
                          offer.variant!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: mutedText, fontSize: 11.sp),
                        ),
                      ],
                    ],
                  ),
                ),
                if (offer.hasPendingUpdate) ...[
                  UIHelper.horizontalSpace(8.w),
                  SupplierStockStatusBadge(
                    label: 'supplier_stock_pending_review'.tr,
                    color: warningYellow,
                  ),
                ],
              ],
            ),
          ),
          Divider(height: 1, color: border),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 13.h, 16.w, 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.inventory_outlined,
                      size: 17.sp,
                      color: mutedText,
                    ),
                    UIHelper.horizontalSpace(7.w),
                    Expanded(
                      child: Text(
                        'supplier_stock_current_quantity'.tr,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: mutedText,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    UIHelper.horizontalSpace(8.w),
                    Text(
                      NumberFormat.decimalPattern().format(
                        offer.availableQuantity,
                      ),
                      style: TextStyle(
                        color: mainText,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                UIHelper.verticalSpace(16.h),
                Form(
                  key: _formKey,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final quantityField = _quantityField(context);
                      final noteField = _noteField(context);
                      if (constraints.maxWidth >= 540) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 1, child: quantityField),
                            UIHelper.horizontalSpace(12.w),
                            Expanded(flex: 2, child: noteField),
                          ],
                        );
                      }
                      return Column(children: [quantityField, noteField]);
                    },
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    height: 44.h,
                    child: ElevatedButton.icon(
                      onPressed: widget.isSubmitting ? null : _submit,
                      icon: widget.isSubmitting
                          ? SizedBox(
                              width: 16.w,
                              height: 16.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 16),
                      label: Text(
                        'supplier_stock_submit_update'.tr,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryOrange,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: primaryOrange.withValues(
                          alpha: 0.55,
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11.r),
                        ),
                      ),
                    ),
                  ),
                ),
                if (offer.recentUpdates.isNotEmpty) ...[
                  UIHelper.verticalSpace(18.h),
                  Text(
                    'supplier_stock_recent_updates'.tr,
                    style: TextStyle(
                      color: mainText,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  UIHelper.verticalSpace(8.h),
                  ...offer.recentUpdates
                      .take(3)
                      .map(
                        (update) => Padding(
                          padding: EdgeInsets.only(bottom: 6.h),
                          child: SupplierStockUpdateRow(update: update),
                        ),
                      ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quantityField(BuildContext context) {
    return _StockInput(
      label: 'supplier_stock_new_quantity'.tr,
      requiredField: true,
      child: TextFormField(
        controller: _quantityController,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        textInputAction: TextInputAction.next,
        validator: (value) {
          final quantity = int.tryParse(value?.trim() ?? '');
          return quantity == null || quantity < 0
              ? 'supplier_stock_quantity_invalid'.tr
              : null;
        },
        decoration: _stockInputDecoration(
          context,
          hint: 'supplier_stock_quantity_hint'.tr,
        ),
      ),
    );
  }

  Widget _noteField(BuildContext context) {
    return _StockInput(
      label: 'supplier_stock_note'.tr,
      child: TextFormField(
        controller: _noteController,
        minLines: 1,
        maxLines: 3,
        maxLength: 1000,
        maxLengthEnforcement: MaxLengthEnforcement.enforced,
        textCapitalization: TextCapitalization.sentences,
        decoration: _stockInputDecoration(
          context,
          hint: 'supplier_stock_note_hint'.tr,
        ).copyWith(counterText: ''),
      ),
    );
  }
}

/// A form field with its label above (and a red * when [requiredField]).
class _StockInput extends StatelessWidget {
  final String label;
  final bool requiredField;
  final Widget child;

  const _StockInput({
    required this.label,
    required this.child,
    this.requiredField = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = AppColorsTheme.textMainColor(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: label,
              style: TextStyle(
                color: textColor,
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
              ),
              children: [
                if (requiredField)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: errorRed),
                  ),
              ],
            ),
          ),
          UIHelper.verticalSpace(5.h),
          child,
        ],
      ),
    );
  }
}

InputDecoration _stockInputDecoration(
  BuildContext context, {
  required String hint,
}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(11.r),
    borderSide: BorderSide(color: AppColorsTheme.borderColor(context)),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      color: AppColorsTheme.textMutedColor(context),
      fontSize: 12.sp,
    ),
    filled: true,
    fillColor: AppColorsTheme.inputFill(context),
    contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
    enabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: const BorderSide(color: primaryOrange, width: 1.4),
    ),
    errorBorder: border.copyWith(borderSide: const BorderSide(color: errorRed)),
    focusedErrorBorder: border.copyWith(
      borderSide: const BorderSide(color: errorRed, width: 1.4),
    ),
  );
}
