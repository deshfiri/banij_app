import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/error_message.dart';
import '../../../../../../helpers/toast.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_withdrawal_model.dart';
import '../../controllers/supplier_withdrawal_request_controller.dart';

/// The sheet a withdrawal is requested from: the available balance and
/// minimum, the amount, the payout destination (the default method chosen
/// to start) and the submit button. Once the request is sent it closes,
/// says so and calls [onSubmitted]. Pass a [controller] to drive it from
/// outside (tests); otherwise it creates one for [options].
class SupplierWithdrawalRequestSheet extends StatelessWidget {
  final SupplierWithdrawalOptionsModel options;
  final bool isLoading;
  final VoidCallback onSubmitted;
  final SupplierWithdrawalRequestController? controller;

  const SupplierWithdrawalRequestSheet({
    super.key,
    required this.options,
    required this.isLoading,
    required this.onSubmitted,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final view = _WithdrawalRequestView(
      options: options,
      isLoading: isLoading,
      onSubmitted: onSubmitted,
    );
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(value: controller, child: view);
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierWithdrawalRequestController(options),
      child: view,
    );
  }
}

/// The sheet's content, rebuilt as the method or the submitting state
/// changes.
class _WithdrawalRequestView extends StatelessWidget {
  final SupplierWithdrawalOptionsModel options;
  final bool isLoading;
  final VoidCallback onSubmitted;

  const _WithdrawalRequestView({
    required this.options,
    required this.isLoading,
    required this.onSubmitted,
  });

  /// Sends the request through the controller. An invalid amount or method
  /// only shows why; a sent request closes the sheet, says so and calls
  /// [onSubmitted]; a failed one shows the API's reason.
  Future<void> _submit(BuildContext context) async {
    final controller = context.read<SupplierWithdrawalRequestController>();
    try {
      await controller.submit();
      if (!context.mounted) return;
      Navigator.pop(context);
      ToastUtil.showSuccessMessage(
        'Withdrawal request submitted successfully!'.tr,
      );
      onSubmitted();
    } on SupplierWithdrawalRequestInvalid catch (invalid) {
      ToastUtil.showErrorMessage(invalid.message.tr);
    } catch (error) {
      ToastUtil.showErrorMessage(error.apiErrorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierWithdrawalRequestController>();
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final available = options.availableBalance?.formatted ?? '৳0.00';
    final minimum = options.minimum?.formatted ?? '৳500.00';

    return Container(
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, bottomInset + 20.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColorsTheme.borderColor(context),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
            UIHelper.verticalSpace(14.h),
            Text(
              'supplier_withdrawal_request'.tr,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w900,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
            UIHelper.verticalSpace(6.h),
            Text(
              'Available: $available  •  Minimum: $minimum',
              style: TextStyle(
                fontSize: 11.sp,
                color: AppColorsTheme.textMutedColor(context),
              ),
            ),
            UIHelper.verticalSpace(16.h),
            Text(
              'Withdrawal amount (BDT)'.tr,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
            UIHelper.verticalSpace(6.h),
            TextField(
              controller: controller.amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColorsTheme.textMainColor(context),
              ),
              decoration: _sheetInputDecoration(context),
            ),
            UIHelper.verticalSpace(14.h),
            _PayoutMethodSelector(
              methods: options.methods,
              selectedMethod: controller.selectedMethod,
              onSelect: controller.selectMethod,
            ),
            UIHelper.verticalSpace(20.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                onPressed: isLoading || controller.isSubmitting
                    ? null
                    : () => _submit(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryOrange,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  controller.isSubmitting ? 'submitting'.tr : 'Submit request'.tr,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _sheetInputDecoration(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      filled: true,
      fillColor: AppColorsTheme.background(context),
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
      enabledBorder: border(AppColorsTheme.borderColor(context)),
      focusedBorder: border(primaryOrange, 1.5),
    );
  }
}

/// "Payout destination" with each method to choose from, or a note when
/// there are none.
class _PayoutMethodSelector extends StatelessWidget {
  final List<SupplierPayoutMethodModel> methods;
  final SupplierPayoutMethodModel? selectedMethod;
  final ValueChanged<SupplierPayoutMethodModel> onSelect;

  const _PayoutMethodSelector({
    required this.methods,
    required this.selectedMethod,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Payout destination'.tr,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
            ),
            Semantics(
              label: 'add_payout_method'.tr,
              child: CircleAvatar(
                radius: 18.r,
                backgroundColor: primaryOrange.withValues(alpha: 0.12),
                child: Icon(
                  Icons.add_rounded,
                  size: 20.sp,
                  color: primaryOrange,
                ),
              ),
            ),
          ],
        ),
        UIHelper.verticalSpace(8.h),
        if (methods.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
            decoration: BoxDecoration(
              color: AppColorsTheme.background(context),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColorsTheme.borderColor(context)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20.sp,
                  color: AppColorsTheme.textMutedColor(context),
                ),
                UIHelper.horizontalSpace(10.w),
                Expanded(
                  child: Text(
                    'No payout methods available'.tr,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          for (var index = 0; index < methods.length; index++) ...[
            if (index > 0) UIHelper.verticalSpace(8.h),
            _PayoutMethodCard(
              method: methods[index],
              isSelected: selectedMethod?.id == methods[index].id,
              onTap: () => onSelect(methods[index]),
            ),
          ],
      ],
    );
  }
}

/// One payout method with its type, masked number and default mark; the
/// selected one is outlined and its radio checked.
class _PayoutMethodCard extends StatelessWidget {
  final SupplierPayoutMethodModel method;
  final bool isSelected;
  final VoidCallback onTap;

  const _PayoutMethodCard({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = method.label.isNotEmpty ? method.label : method.typeLabel;
    final accountDetail = [
      if (method.typeLabel.isNotEmpty && title != method.typeLabel)
        method.typeLabel,
      if (method.maskedNumber.isNotEmpty) method.maskedNumber,
    ].join('  •  ');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: isSelected
                ? primaryOrange.withValues(alpha: isDark ? 0.14 : 0.07)
                : AppColorsTheme.background(context),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isSelected
                  ? primaryOrange
                  : AppColorsTheme.borderColor(context),
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: primaryOrange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20.sp,
                  color: primaryOrange,
                ),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                    if (accountDetail.isNotEmpty) ...[
                      UIHelper.verticalSpace(3.h),
                      Text(
                        accountDetail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: AppColorsTheme.textMutedColor(context),
                        ),
                      ),
                    ],
                    if (method.isDefault) ...[
                      UIHelper.verticalSpace(5.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: successGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          'Default'.tr,
                          style: TextStyle(
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w700,
                            color: successGreen,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              Icon(
                isSelected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 21.sp,
                color: isSelected
                    ? primaryOrange
                    : AppColorsTheme.textMutedColor(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
