import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../model/partner_website_models.dart';

/// One category in the arrange list: drag handle, name and product count
/// (or "Hidden"), the shown/hidden switch and Rename / Remove; a spinner in
/// place of the controls while [busy].
class WebsiteCategoryTile extends StatelessWidget {
  final WebsiteCategory category;

  /// Its place in the list, for the drag handle and the strip colour.
  final int index;
  final bool busy;
  final ValueChanged<bool> onActiveChanged;
  final VoidCallback onRename;
  final VoidCallback onRemove;

  const WebsiteCategoryTile({
    super.key,
    required this.category,
    required this.index,
    required this.busy,
    required this.onActiveChanged,
    required this.onRename,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return AccentStripCard(
      accentColor: AccentStripCard.accentAt(index),
      radius: 14,
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: Padding(
              padding: EdgeInsets.all(8.w),
              child: Icon(Icons.drag_indicator_rounded, color: AppColorsTheme.textMutedColor(context)),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w800,
                    color: category.isActive
                        ? AppColorsTheme.textMainColor(context)
                        : AppColorsTheme.textMutedColor(context),
                  ),
                ),
                UIHelper.verticalSpace(2.h),
                Text(
                  '${category.productsCount} ${'products'.tr}${category.isActive ? '' : ' · ${'Hidden'.tr}'}',
                  style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context)),
                ),
              ],
            ),
          ),
          if (busy)
            Padding(
              padding: EdgeInsets.all(12.w),
              child: SizedBox.square(
                dimension: 18.sp,
                child: const CircularProgressIndicator(strokeWidth: 2, color: primaryOrange),
              ),
            )
          else ...[
            Tooltip(
              message: (category.isActive ? 'Shown on the storefront' : 'Hidden from the storefront').tr,
              child: Switch.adaptive(
                value: category.isActive,
                activeTrackColor: primaryOrange,
                onChanged: onActiveChanged,
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: AppColorsTheme.textMutedColor(context)),
              onSelected: (action) => action == 'rename' ? onRename() : onRemove(),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'rename', child: Text('Rename'.tr)),
                PopupMenuItem(
                  value: 'remove',
                  child: Text('Remove'.tr, style: const TextStyle(color: errorRed)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
