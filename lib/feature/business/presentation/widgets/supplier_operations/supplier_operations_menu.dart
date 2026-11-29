import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color.dart';
import '../../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';
import 'supplier_operation_items.dart';

/// The Operations items as a three-column grid of tiles, styled like the
/// dashboard's Quick Access tiles. Tiles with a route get the chevron badge
/// and open it; the others are display only. For use inside a scroll view
/// (shrink-wraps, does not scroll itself).
class SupplierOperationsMenu extends StatelessWidget {
  final List<SupplierOperationItem> items;

  const SupplierOperationsMenu({super.key, required this.items});

  /// Tile height: 122.h, or more when the content needs it (short screens,
  /// large system text) — padding, card border, icon bubble, gap and a
  /// two-line title, plus a little rounding room.
  static double tileExtent(BuildContext context) {
    final title = MediaQuery.textScalerOf(context).scale(_OperationTile.titleSize) * _OperationTile.titleHeight * 2;
    final content = (_OperationTile.verticalPadding + 1.w) * 2 +
        _OperationTile.bubbleSize +
        _OperationTile.gap +
        title +
        2;
    return content > 122.h ? content : 122.h;
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.h,
        mainAxisExtent: tileExtent(context),
      ),
      itemCount: items.length,
      itemBuilder: (_, index) => _OperationTile(item: items[index]),
    );
  }
}

class _OperationTile extends StatelessWidget {
  final SupplierOperationItem item;

  const _OperationTile({required this.item});

  static double get titleSize => 11.5.sp;
  static const double titleHeight = 1.25;
  static double get iconSize => 23.sp;
  static double get bubblePadding => 11.w;
  static double get bubbleSize => iconSize + bubblePadding * 2;
  static double get verticalPadding => 8.w;
  static double get gap => 8.w;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final route = item.routeName;
    final radius = BorderRadius.circular(22.r);

    final content = Stack(
      children: [
        if (route != null)
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(color: primaryOrange.withValues(alpha: 0.14), shape: BoxShape.circle),
              child: Icon(Icons.chevron_right_rounded, color: primaryOrange, size: 14.sp),
            ),
          ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(bubblePadding),
                decoration: BoxDecoration(
                  color: isDark ? AppColorsTheme.innerCardBg(context) : lightBackground,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: primaryOrange.withValues(alpha: isDark ? 0.2 : 0.12),
                      blurRadius: 8.r,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(item.icon, color: primaryOrange, size: iconSize),
              ),
              SizedBox(height: gap),
              Text(
                item.titleKey.tr,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: titleSize,
                  height: titleHeight,
                  fontWeight: FontWeight.bold,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final decoration = DashboardCardDecoration.of(context, radius: 22);
    final padding = EdgeInsets.symmetric(vertical: verticalPadding, horizontal: 6.w);

    if (route == null) {
      return Container(padding: padding, decoration: decoration, child: content);
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: radius,
        child: Ink(padding: padding, decoration: decoration, child: content),
      ),
    );
  }
}
