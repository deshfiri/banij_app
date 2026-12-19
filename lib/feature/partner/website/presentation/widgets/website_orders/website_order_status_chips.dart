import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/partner_website_models.dart' show FilterOption;

/// "All" plus the statuses the API offers, as a sideways row above the
/// orders; only a gap until the first page names them.
class WebsiteOrderStatusChips extends StatelessWidget {
  /// The statuses the API offers (without "All").
  final List<FilterOption> statuses;

  /// The chosen status; null for "All".
  final String? status;

  /// Whether a page has loaded, so an empty [statuses] is final.
  final bool hasLoaded;
  final ValueChanged<String?> onStatusSelected;

  const WebsiteOrderStatusChips({
    super.key,
    required this.statuses,
    required this.status,
    required this.hasLoaded,
    required this.onStatusSelected,
  });

  @override
  Widget build(BuildContext context) {
    final options = [FilterOption('', 'All'.tr), ...statuses];
    if (statuses.isEmpty && !hasLoaded) return UIHelper.verticalSpace(12.h);

    return SizedBox(
      height: 54.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
        itemCount: options.length,
        separatorBuilder: (_, _) => UIHelper.horizontalSpace(8.w),
        itemBuilder: (context, i) {
          final option = options[i];
          final value = option.value.isEmpty ? null : option.value;
          final selected = status == value;
          return ChoiceChip(
            label: Text(option.label),
            selected: selected,
            showCheckmark: false,
            visualDensity: VisualDensity.compact,
            selectedColor: primaryOrange,
            backgroundColor: AppColorsTheme.cardBg(context),
            side: BorderSide(color: selected ? primaryOrange : AppColorsTheme.borderColor(context)),
            shape: const StadiumBorder(),
            labelStyle: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColorsTheme.textMainColor(context),
            ),
            onSelected: (_) => onStatusSelected(value),
          );
        },
      ),
    );
  }
}
