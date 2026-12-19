import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../../constants/color.dart';

/// The filled, rounded input look of the edit product sheet, with a lock when [locked].
InputDecoration editProductInputDecoration(BuildContext context, String label, {bool locked = false}) =>
    InputDecoration(
      labelText: label,
      suffixIcon: locked ? Icon(Icons.lock_outline_rounded, size: 18.sp) : null,
      filled: true,
      fillColor: AppColorsTheme.inputFill(context),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: AppColorsTheme.borderColor(context)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: AppColorsTheme.borderColor(context)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: primaryOrange, width: 1.4),
      ),
      isDense: true,
    );

/// A bold section heading in the edit product sheet.
class EditProductSectionLabel extends StatelessWidget {
  final String text;

  const EditProductSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 8.h),
    child: Text(
      text,
      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
    ),
  );
}

/// A Taka amount field (digits and a dot), disabled when [locked].
class EditProductMoneyField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool locked;

  const EditProductMoneyField({super.key, required this.controller, required this.hint, required this.locked});

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    enabled: !locked,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
    decoration: editProductInputDecoration(context, hint, locked: locked).copyWith(prefixText: '৳ '),
  );
}

/// A text field with a length counter, disabled when [locked].
class EditProductTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLength;
  final int maxLines;
  final bool locked;

  const EditProductTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.maxLength,
    this.maxLines = 1,
    required this.locked,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    enabled: !locked,
    maxLength: maxLength,
    maxLines: maxLines,
    decoration: editProductInputDecoration(context, hint, locked: locked),
  );
}

/// A date shown as "dd MMM yyyy" (or "—"); tap to pick, × to clear, a lock when [locked].
class EditProductDateButton extends StatelessWidget {
  final String label;
  final DateTime? value;
  final bool locked;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const EditProductDateButton({
    super.key,
    required this.label,
    required this.value,
    required this.locked,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: locked ? null : onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: InputDecorator(
        decoration: editProductInputDecoration(context, label, locked: locked).copyWith(
          suffixIcon: value != null && !locked
              ? IconButton(
                  icon: Icon(Icons.close_rounded, size: 16.sp),
                  onPressed: onClear,
                )
              : Icon(locked ? Icons.lock_outline_rounded : Icons.calendar_today_rounded, size: 16.sp),
        ),
        child: Text(
          value == null ? '—' : DateFormat('dd MMM yyyy').format(value!),
          style: TextStyle(fontSize: 13.sp, color: AppColorsTheme.textMainColor(context)),
        ),
      ),
    );
  }
}
