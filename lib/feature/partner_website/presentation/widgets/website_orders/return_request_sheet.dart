import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../common_widget/gradient_button.dart';
import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../model/website_order_models.dart';
import 'order_ui.dart';

/// Bottom sheet to ask for a return for the customer: a reason, how many of
/// each returnable line go back (up to what `returnable.lines` allows), and
/// an optional note. [onSubmit] sends it and returns null or the server's
/// message; the sheet closes with true once it succeeds.
class ReturnRequestSheet extends StatefulWidget {
  final WebsiteOrderDetail order;

  /// Reused on a retry, so a retry is the same request.
  final String idempotencyKey;
  final Future<String?> Function(ReturnRequestInput input) onSubmit;

  const ReturnRequestSheet({super.key, required this.order, required this.idempotencyKey, required this.onSubmit});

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
  State<ReturnRequestSheet> createState() => _ReturnRequestSheetState();
}

class _ReturnRequestSheetState extends State<ReturnRequestSheet> {
  late final List<ReturnableLine> _lines = widget.order.returnable.returnableLines;
  late final Map<String, int> _qty = {for (final l in _lines) l.sku: _lines.length == 1 ? l.max : 0};
  final _note = TextEditingController();
  String _reason = '';
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  ReturnRequestInput get _input => ReturnRequestInput(
        reason: _reason,
        lines: _qty,
        note: _note.text,
        idempotencyKey: widget.idempotencyKey,
      );

  Future<void> _submit() async {
    if (!_input.isComplete || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final error = await widget.onSubmit(_input);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _sending = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final main = AppColorsTheme.textMainColor(context);
    final muted = AppColorsTheme.textMutedColor(context);
    final complete = _input.isComplete;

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
                    decoration: BoxDecoration(color: AppColorsTheme.borderColor(context), borderRadius: BorderRadius.circular(2.r)),
                  ),
                ),
                UIHelper.verticalSpace(14.h),
                Text('Request a return'.tr, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900, color: main)),
                UIHelper.verticalSpace(4.h),
                Text(
                  '${'Order'.tr} #${widget.order.summary.reference} · ${'Asked for on the customer\'s behalf.'.tr}',
                  style: TextStyle(fontSize: 12.sp, color: muted),
                ),
                UIHelper.verticalSpace(18.h),
                _Label('Why is it coming back?'.tr),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    for (final reason in widget.order.reasons)
                      ChoiceChip(
                        avatar: Icon(
                          OrderUi.reasonIcon(reason),
                          size: 16.sp,
                          color: _reason == reason ? Colors.white : primaryOrange,
                        ),
                        label: Text(OrderUi.reason(reason)),
                        selected: _reason == reason,
                        showCheckmark: false,
                        selectedColor: primaryOrange,
                        backgroundColor: AppColorsTheme.innerCardBg(context),
                        side: BorderSide(color: _reason == reason ? primaryOrange : AppColorsTheme.borderColor(context)),
                        shape: const StadiumBorder(),
                        labelStyle: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                          color: _reason == reason ? Colors.white : main,
                        ),
                        onSelected: (_) => setState(() => _reason = reason),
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
                      for (var i = 0; i < _lines.length; i++) ...[
                        if (i > 0) Divider(height: 1, color: AppColorsTheme.borderColor(context)),
                        _LineStepper(
                          line: _lines[i],
                          value: _qty[_lines[i].sku] ?? 0,
                          onChanged: (v) => setState(() => _qty[_lines[i].sku] = v),
                        ),
                      ],
                    ],
                  ),
                ),
                UIHelper.verticalSpace(18.h),
                _Label('Note (optional)'.tr),
                TextField(
                  controller: _note,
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
                if (_error != null) ...[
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
                        Expanded(child: Text(_error!, style: TextStyle(fontSize: 12.sp, color: errorRed))),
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
                    isLoading: _sending,
                    onPressed: complete ? _submit : () {},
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

class _LineStepper extends StatelessWidget {
  final ReturnableLine line;
  final int value;
  final ValueChanged<int> onChanged;

  const _LineStepper({required this.line, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 6.w, 8.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
                ),
                UIHelper.verticalSpace(2.h),
                Text(
                  [
                    if (line.variant != null) line.variant!,
                    '${'Up to'.tr} ${line.max}',
                  ].join(' · '),
                  style: TextStyle(fontSize: 11.sp, color: muted),
                ),
              ],
            ),
          ),
          _StepButton(icon: Icons.remove_rounded, onTap: value > 0 ? () => onChanged(value - 1) : null),
          SizedBox(
            width: 32.w,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w900,
                color: value > 0 ? primaryOrange : AppColorsTheme.textMainColor(context),
              ),
            ),
          ),
          _StepButton(icon: Icons.add_rounded, onTap: value < line.max ? () => onChanged(value + 1) : null),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: enabled ? primaryOrange.withValues(alpha: 0.12) : AppColorsTheme.borderColor(context).withValues(alpha: 0.4),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(6.w),
          child: Icon(icon, size: 18.sp, color: enabled ? primaryOrange : AppColorsTheme.textMutedColor(context)),
        ),
      ),
    );
  }
}
