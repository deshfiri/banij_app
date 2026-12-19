import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../addresses/address_type_style.dart';

/// Business / Operational / Shipping selector: equal-width tiles with an
/// icon; the selected tile is tinted in its type colour.
class AddressTypeChips extends StatelessWidget {
  final List<String> types;
  final String selectedType;
  final ValueChanged<String> onSelected;

  const AddressTypeChips({super.key, required this.types, required this.selectedType, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < types.length; i++) ...[
          if (i > 0) UIHelper.horizontalSpace(8.w),
          Expanded(child: _TypeTile(type: types[i], isSelected: types[i] == selectedType, onTap: onSelected)),
        ],
      ],
    );
  }
}

class _TypeTile extends StatelessWidget {
  final String type;
  final bool isSelected;
  final ValueChanged<String> onTap;

  const _TypeTile({required this.type, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = addressTypeStyle(type);
    final label = type.isEmpty ? type : type[0].toUpperCase() + type.substring(1);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: () => onTap(type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 4.w),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.12) : AppColorsTheme.background(context),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isSelected ? color : AppColorsTheme.borderColor(context),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20.sp, color: isSelected ? color : AppColorsTheme.textMutedColor(context)),
              UIHelper.verticalSpace(6.h),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? color : AppColorsTheme.textMainColor(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
