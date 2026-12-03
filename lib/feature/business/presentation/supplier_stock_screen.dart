import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/toast.dart';
import '../../../helpers/ui_helpers.dart';
import '../../dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../model/supplier_stock_model.dart';
import 'controllers/supplier_stock_controller.dart';

class SupplierStockScreen extends StatelessWidget {
  final SupplierStockController? controller;

  const SupplierStockScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller!,
        child: const _SupplierStockView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierStockController()..refresh(),
      child: const _SupplierStockView(),
    );
  }
}

class _SupplierStockView extends StatelessWidget {
  const _SupplierStockView();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierStockController>();
    return Scaffold(
      backgroundColor: AppColorsTheme.background(context),
      body: Column(
        children: [
          HeroPageHeader(
            title: 'supplier_stock_title'.tr,
            subtitle: 'supplier_stock_subtitle'.tr,
            scaleOverride: heroScale(context),
          ),
          Expanded(
            child: RefreshIndicator(
              color: primaryOrange,
              onRefresh: controller.refresh,
              child: _stockList(context, controller),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stockList(BuildContext context, SupplierStockController controller) {
    if (controller.isLoading && controller.offers.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        children: [
          SizedBox(
            height: 300.h,
            child: const Center(
              child: CircularProgressIndicator(color: primaryOrange),
            ),
          ),
        ],
      );
    }

    if (controller.error != null && controller.offers.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        children: [
          SizedBox(
            height: 260.h,
            child: EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              message: 'supplier_stock_load_error'.tr,
              subtitle: controller.error,
            ),
          ),
          Center(
            child: TextButton.icon(
              onPressed: controller.refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Retry'.tr),
            ),
          ),
        ],
      );
    }

    if (controller.offers.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        children: [
          SizedBox(
            height: 280.h,
            child: EmptyStateWidget(
              icon: Icons.inventory_2_outlined,
              message: 'supplier_stock_empty'.tr,
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 30.h),
      itemCount: controller.offers.length + (controller.error == null ? 0 : 1),
      separatorBuilder: (_, _) => UIHelper.verticalSpace(13.h),
      itemBuilder: (context, index) {
        if (index == 0 && controller.error != null) {
          return _StockErrorBanner(message: controller.error!);
        }
        final offerIndex = index - (controller.error == null ? 0 : 1);
        final offer = controller.offers[offerIndex];
        return _SupplierStockOfferCard(
          key: ValueKey(offer.id),
          offer: offer,
          isSubmitting: controller.submittingOfferIds.contains(offer.id),
          onSubmit: (quantity, note) => controller.submitUpdate(
            offerId: offer.id,
            quantity: quantity,
            note: note,
          ),
        );
      },
    );
  }
}

class _SupplierStockOfferCard extends StatefulWidget {
  final SupplierStockOfferModel offer;
  final bool isSubmitting;
  final Future<void> Function(int quantity, String note) onSubmit;

  const _SupplierStockOfferCard({
    super.key,
    required this.offer,
    required this.isSubmitting,
    required this.onSubmit,
  });

  @override
  State<_SupplierStockOfferCard> createState() =>
      _SupplierStockOfferCardState();
}

class _SupplierStockOfferCardState extends State<_SupplierStockOfferCard> {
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
      await _showSuccessDialog();
    } catch (error) {
      if (!mounted) return;
      ToastUtil.showErrorMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> _showSuccessDialog() {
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
                  _StockStatusBadge(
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
                          child: _StockUpdateRow(update: update),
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

class _StockUpdateRow extends StatelessWidget {
  final SupplierStockUpdateModel update;

  const _StockUpdateRow({required this.update});

  @override
  Widget build(BuildContext context) {
    final quantity = update.quantity;
    final status = update.statusLabel.isNotEmpty
        ? update.statusLabel
        : update.status.replaceAll('_', ' ');
    final date = DateTime.tryParse(update.createdAt);
    final dateText = date == null
        ? update.createdAt
        : DateFormat.yMd().format(date.toLocal());
    final color = switch (update.status.toLowerCase()) {
      'pending' => warningYellow,
      'approved' => successGreen,
      'rejected' || 'cancelled' => errorRed,
      _ => AppColorsTheme.textMutedColor(context),
    };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: AppColorsTheme.innerCardBg(context),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          Icon(Icons.history_rounded, size: 15.sp, color: color),
          UIHelper.horizontalSpace(7.w),
          if (quantity != null)
            Text(
              NumberFormat.decimalPattern().format(quantity),
              style: TextStyle(
                color: AppColorsTheme.textMainColor(context),
                fontSize: 12.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
          if (status.isNotEmpty) ...[
            UIHelper.horizontalSpace(7.w),
            _StockStatusBadge(label: status, color: color),
          ],
          const Spacer(),
          if (dateText.isNotEmpty)
            Text(
              dateText,
              style: TextStyle(
                color: AppColorsTheme.textMutedColor(context),
                fontSize: 10.sp,
              ),
            ),
        ],
      ),
    );
  }
}

class _StockStatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StockStatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: 110.w),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 9.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _StockErrorBanner extends StatelessWidget {
  final String message;

  const _StockErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: errorRed.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: errorRed.withValues(alpha: 0.25)),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: AppColorsTheme.textMainColor(context),
          fontSize: 11.sp,
        ),
      ),
    );
  }
}
