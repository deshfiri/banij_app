import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../../common_widget/form/form_field_decoration.dart';

/// Searchable dropdown for a location level (division, district, ...).
/// Items are raw maps with `name_en` / `name`. Disabled (faded) when
/// [onChanged] is null.
class LocationDropdown extends StatelessWidget {
  final String hint;
  final List<dynamic> items;
  final dynamic selectedValue;
  final ValueChanged<dynamic>? onChanged;
  final TextEditingController searchController;
  final IconData icon;

  const LocationDropdown({
    super.key,
    required this.hint,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
    required this.searchController,
    this.icon = Icons.place_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final mainColor = AppColorsTheme.textMainColor(context);
    final mutedColor = AppColorsTheme.textMutedColor(context);
    final isEnabled = onChanged != null;
    final hasValue = selectedValue != null;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: isEnabled ? 1 : 0.55,
      child: Container(
        decoration: BoxDecoration(
          color: AppColorsTheme.background(context),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: hasValue ? primaryOrange.withValues(alpha: 0.6) : AppColorsTheme.borderColor(context),
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton2<dynamic>(
            isExpanded: true,
            hint: Row(
              children: [
                Icon(icon, size: 18.sp, color: isEnabled ? primaryOrange : mutedColor),
                UIHelper.horizontalSpace(10.w),
                Expanded(
                  child: Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5.sp, color: mutedColor),
                  ),
                ),
              ],
            ),
            selectedItemBuilder: (context) => items.map((item) {
              final name = item['name_en'] ?? item['name'] ?? 'Item';
              return Row(
                children: [
                  Icon(icon, size: 18.sp, color: primaryOrange),
                  UIHelper.horizontalSpace(10.w),
                  Expanded(
                    child: Text(
                      name.toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: mainColor),
                    ),
                  ),
                ],
              );
            }).toList(),
            items: items.map((item) {
              final name = item['name_en'] ?? item['name'] ?? 'Item';
              return DropdownMenuItem<dynamic>(
                value: item,
                child: Text(
                  name.toString(),
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: mainColor),
                ),
              );
            }).toList(),
            value: selectedValue,
            onChanged: onChanged,
            buttonStyleData: ButtonStyleData(height: 48.h, padding: EdgeInsets.only(left: 12.w, right: 6.w)),
            iconStyleData: IconStyleData(
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              iconEnabledColor: primaryOrange,
              iconDisabledColor: mutedColor,
              iconSize: 22.sp,
            ),
            dropdownStyleData: DropdownStyleData(
              maxHeight: 280.h,
              offset: Offset(0, -4.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                color: AppColorsTheme.cardBg(context),
                border: Border.all(color: AppColorsTheme.borderColor(context)),
              ),
            ),
            menuItemStyleData: MenuItemStyleData(
              height: 42.h,
              padding: EdgeInsets.symmetric(horizontal: 14.w),
            ),
            dropdownSearchData: DropdownSearchData(
              searchController: searchController,
              searchInnerWidgetHeight: 56.h,
              searchInnerWidget: Padding(
                padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 4.h),
                child: TextFormField(
                  controller: searchController,
                  cursorColor: primaryOrange,
                  style: TextStyle(fontSize: 13.sp, color: mainColor),
                  decoration: formFieldDecoration(context, hint: 'Search...', icon: Icons.search_rounded),
                ),
              ),
              searchMatchFn: (item, searchValue) {
                final name = (item.child as Text).data ?? '';
                return name.toLowerCase().contains(searchValue.toLowerCase());
              },
            ),
            onMenuStateChange: (isOpen) {
              if (!isOpen) {
                searchController.clear();
              }
            },
          ),
        ),
      ),
    );
  }
}
