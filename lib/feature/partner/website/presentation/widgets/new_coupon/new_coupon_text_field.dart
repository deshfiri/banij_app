import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/custom_field_label.dart';
import '../../../../../../common_widget/custom_form_field.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// A labelled field of the new coupon form. [symbol] (৳ or %) leads the
/// input; [validator] returns a message that is translated here.
class NewCouponTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final bool isRequired;
  final String? symbol;
  final IconData? icon;
  final TextInputType? keyboard;
  final List<TextInputFormatter>? formatters;
  final String? Function(String value)? validator;

  const NewCouponTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.isRequired = false,
    this.symbol,
    this.icon,
    this.keyboard,
    this.formatters,
    this.validator,
  });

  /// Digits and a dot, for amounts.
  static final moneyFormatters = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))];

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // One line of a set height, so two fields side by side stay level.
        SizedBox(
          height: 13.sp * 1.5,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CustomFieldLabel(label: label.tr, isRequired: isRequired, padding: EdgeInsets.zero),
          ),
        ),
        UIHelper.verticalSpace(8.h),
        CustomFormField(
          controller: controller,
          hintText: hint.tr,
          hintFontSize: 13.sp,
          inputType: keyboard,
          inputFormatters: formatters,
          prefixIcon: symbol != null
              ? Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    symbol!,
                    style: TextStyle(fontSize: 15.sp, height: 1.2, fontWeight: FontWeight.w800, color: primaryOrange),
                  ),
                )
              : icon == null
                  ? null
                  : Icon(icon, size: 18.sp, color: muted),
          validator: (value) => validator?.call(value ?? '')?.tr,
        ),
      ],
    );
  }
}
