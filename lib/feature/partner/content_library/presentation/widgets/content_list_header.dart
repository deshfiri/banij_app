import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../shared/dashboard/presentation/widgets/quick_access_section_widget.dart';
import '../controllers/content_library_controller.dart';
import 'content_library_ui.dart';

/// How many products are listed, beside the sort menu.
class ContentListHeader extends StatelessWidget {
  final int count;
  final ContentSort sort;
  final ValueChanged<ContentSort> onSortSelected;

  const ContentListHeader({super.key, required this.count, required this.sort, required this.onSortSelected});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: DashboardSectionHeader(title: ContentLibraryUi.productCount(count))),
        UIHelper.horizontalSpace(8.w),
        PopupMenuButton<ContentSort>(
          initialValue: sort,
          tooltip: 'Sort by'.tr,
          onSelected: onSortSelected,
          itemBuilder: (_) => [
            for (final option in ContentSort.values)
              PopupMenuItem(
                value: option,
                child: Text(
                  option.label.tr,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: option == sort ? FontWeight.w800 : FontWeight.w500,
                    color: option == sort ? primaryOrange : AppColorsTheme.textMainColor(context),
                  ),
                ),
              ),
          ],
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.swap_vert_rounded, size: 16.sp, color: primaryOrange),
                UIHelper.horizontalSpace(4.w),
                Text(
                  sort.label.tr,
                  style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w500, color: primaryOrange),
                ),
                Icon(Icons.arrow_drop_down_rounded, size: 18.sp, color: primaryOrange),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
