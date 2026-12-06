import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../partner_website/model/partner_website_models.dart' show FilterOption;
import '../../../model/customer_models.dart';
import '../customer_ui.dart';

/// A sideways row of filters above the list: who (Registered, Guests,
/// All), where they bought (Website, Connected stores; tap again for both)
/// and, with more than one store, a store menu.
class CustomerFilterBar extends StatelessWidget {
  final String audience;
  final String? source;
  final List<FilterOption> stores;
  final String? store;

  /// The chosen store's name; null for every store.
  final String? storeLabel;
  final ValueChanged<String> onAudienceSelected;
  final ValueChanged<String> onSourceToggled;
  final ValueChanged<String?> onStoreSelected;

  const CustomerFilterBar({
    super.key,
    required this.audience,
    required this.source,
    required this.stores,
    required this.store,
    required this.storeLabel,
    required this.onAudienceSelected,
    required this.onSourceToggled,
    required this.onStoreSelected,
  });

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      for (final value in CustomerAudience.values)
        _FilterChip(
          label: CustomerUi.audienceLabel(value),
          selected: audience == value,
          onTap: () => onAudienceSelected(value),
        ),
      Center(
        child: Container(width: 1, height: 20.h, color: AppColorsTheme.borderColor(context)),
      ),
      for (final (value, label) in [
        (CustomerSource.website, 'customers_source_website'),
        (CustomerSource.external, 'customers_filter_external'),
      ])
        _FilterChip(
          label: label.tr,
          icon: CustomerUi.sourceIcon(value),
          selected: source == value,
          onTap: () => onSourceToggled(value),
        ),
      if (stores.length > 1)
        PopupMenuButton<String>(
          initialValue: store ?? '',
          tooltip: 'customers_all_stores'.tr,
          onSelected: (value) => onStoreSelected(value.isEmpty ? null : value),
          itemBuilder: (_) => [
            for (final option in [FilterOption('', 'customers_all_stores'.tr), ...stores])
              PopupMenuItem(
                value: option.value,
                child: Text(
                  option.label,
                  style: TextStyle(fontSize: 13.sp, color: AppColorsTheme.textMainColor(context)),
                ),
              ),
          ],
          child: _FilterChip(
            label: storeLabel ?? 'customers_all_stores'.tr,
            icon: Icons.store_mall_directory_outlined,
            trailing: Icons.arrow_drop_down_rounded,
            selected: store != null,
          ),
        ),
    ];

    return SizedBox(
      height: 54.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
        itemCount: chips.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }
}

/// Pill that fills orange when [selected]. Without [onTap] it is only the
/// look (the store menu handles the tap).
class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final IconData? trailing;
  final bool selected;
  final VoidCallback? onTap;

  const _FilterChip({required this.label, required this.selected, this.icon, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : AppColorsTheme.textMainColor(context);
    final shape = StadiumBorder(
      side: BorderSide(color: selected ? primaryOrange : AppColorsTheme.borderColor(context)),
    );
    return Material(
      color: selected ? primaryOrange : AppColorsTheme.cardBg(context),
      shape: shape,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14.sp, color: color),
                SizedBox(width: 5.w),
              ],
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 150.w),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: color),
                ),
              ),
              if (trailing != null) Icon(trailing, size: 18.sp, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
