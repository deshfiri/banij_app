import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../common_widget/pill_chip.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../controllers/coupon_date_time_controller.dart';

/// Hour and minute wheels with AM / PM.
class CouponTimePicker extends StatelessWidget {
  final CouponDateTimeController controller;

  const CouponTimePicker({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final main = AppColorsTheme.textMainColor(context);

    return Row(
      children: [
        Icon(Icons.schedule_rounded, size: 18.sp, color: primaryOrange),
        UIHelper.horizontalSpace(6.w),
        Expanded(
          child: Text(
            'Time'.tr,
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: main),
          ),
        ),
        _NumberWheel(
          label: 'Hour'.tr,
          count: 12,
          first: 1,
          initial: controller.hour,
          onChanged: controller.setHour,
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Text(':', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900, color: main)),
        ),
        _NumberWheel(
          label: 'Minute'.tr,
          count: 60,
          first: 0,
          initial: controller.minute,
          onChanged: controller.setMinute,
        ),
        UIHelper.horizontalSpace(12.w),
        for (final (label, isPm) in const [('AM', false), ('PM', true)]) ...[
          if (isPm) UIHelper.horizontalSpace(6.w),
          SizedBox(
            height: 34.h,
            child: PillChip(
              label: label,
              compact: true,
              isSelected: controller.isPm == isPm,
              onTap: () => controller.setPm(isPm),
            ),
          ),
        ],
      ],
    );
  }
}

/// An endless wheel of two-digit numbers. Stateful to own its scroll
/// position.
class _NumberWheel extends StatefulWidget {
  final String label;
  final int count;
  final int first;
  final int initial;
  final ValueChanged<int> onChanged;

  const _NumberWheel({
    required this.label,
    required this.count,
    required this.first,
    required this.initial,
    required this.onChanged,
  });

  @override
  State<_NumberWheel> createState() => _NumberWheelState();
}

class _NumberWheelState extends State<_NumberWheel> {
  late final _scroll = FixedExtentScrollController(initialItem: widget.initial - widget.first);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.label,
      child: SizedBox(
        width: 50.w,
        height: 96.h,
        child: CupertinoPicker(
          scrollController: _scroll,
          itemExtent: 34.h,
          looping: true,
          squeeze: 1.1,
          selectionOverlay: Container(
            decoration: BoxDecoration(
              color: primaryOrange.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: primaryOrange.withValues(alpha: 0.35)),
            ),
          ),
          onSelectedItemChanged: (index) => widget.onChanged(index % widget.count + widget.first),
          children: [
            for (var i = 0; i < widget.count; i++)
              Center(
                child: Text(
                  '${i + widget.first}'.padLeft(2, '0'),
                  // The picker's own default is the iOS system font.
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
