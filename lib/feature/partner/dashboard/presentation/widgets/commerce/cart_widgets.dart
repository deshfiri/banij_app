import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/checkout_shimmer.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';

/// Cart row: image, title + delete, price and − qty + stepper, with a
/// coloured rounded strip down its left side. Used for both server cart
/// lines and local cart items.
class CartItemCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String priceText;
  final int quantity;
  final VoidCallback onRemove;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  /// Colour of the strip down the card's left side.
  final Color accentColor;

  const CartItemCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.priceText,
    required this.quantity,
    required this.onRemove,
    required this.onDecrement,
    required this.onIncrement,
    this.accentColor = primaryOrange,
  });

  /// Strip colours, taken in turn down the list: orange, light orange, teal.
  static const List<Color> accents = [primaryOrange, Color(0xFFFFA262), Color(0xFF328C94)];

  /// The strip colour of the row at [index].
  static Color accentFor(int index) => accents[index % accents.length];

  static const double _radius = 16;

  @override
  Widget build(BuildContext context) {
    final mainColor = AppColorsTheme.textMainColor(context);
    final border = AppColorsTheme.borderColor(context);
    final placeholder = Center(
      child: Icon(Icons.inventory_2_outlined, color: primaryOrange, size: 28.sp),
    );

    // The accent layer sits behind the card and shows down its left side,
    // curving round both rounded corners.
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      decoration: BoxDecoration(
        color: accentColor,
        borderRadius: BorderRadius.circular(_radius.r),
        boxShadow: DashboardCardDecoration.homeShadow(context),
      ),
      child: Container(
        margin: EdgeInsets.only(left: 5.w),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppColorsTheme.cardBg(context),
          borderRadius: BorderRadius.circular(_radius.r),
          border: Border.all(color: border, width: 1.w),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 78.w,
              height: 78.w,
              decoration: BoxDecoration(
                color: AppColorsTheme.innerCardBg(context),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: border),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13.r),
                child: imageUrl.isEmpty
                    ? placeholder
                    : CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => placeholder,
                      ),
              ),
            ),
            UIHelper.horizontalSpace(12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 2.h),
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              height: 1.3,
                              fontWeight: FontWeight.w700,
                              color: mainColor,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      UIHelper.horizontalSpace(8.w),
                      _RemoveButton(onTap: onRemove),
                    ],
                  ),
                  UIHelper.verticalSpace(10.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total'.tr,
                              style: TextStyle(
                                fontSize: 10.5.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColorsTheme.textMutedColor(context),
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                priceText,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.2,
                                  color: primaryOrange,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      UIHelper.horizontalSpace(8.w),
                      // − quantity + in one pill.
                      Container(
                        height: 36.h,
                        padding: EdgeInsets.all(3.w),
                        decoration: BoxDecoration(
                          color: AppColorsTheme.innerCardBg(context),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _QtyButton(icon: Icons.remove_rounded, onTap: onDecrement),
                            SizedBox(
                              width: 34.w,
                              child: Text(
                                '$quantity',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w800,
                                  color: mainColor,
                                ),
                              ),
                            ),
                            _QtyButton(icon: Icons.add_rounded, onTap: onIncrement, filled: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Red "remove item" square.
class _RemoveButton extends StatelessWidget {
  final VoidCallback onTap;

  const _RemoveButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(10.r);
    return Tooltip(
      message: 'Remove item',
      child: Material(
        color: errorRed.withValues(alpha: isDark ? 0.16 : 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: errorRed.withValues(alpha: 0.2)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            width: 32.w,
            height: 32.w,
            child: Icon(Icons.delete_outline_rounded, size: 18.sp, color: errorRed),
          ),
        ),
      ),
    );
  }
}

/// − / + of a cart row's stepper; [filled] is the orange one.
class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  const _QtyButton({required this.icon, required this.onTap, this.filled = false});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(9.r);
    return Material(
      color: filled ? primaryOrange : AppColorsTheme.cardBg(context),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          width: 30.w,
          height: double.infinity,
          child: Icon(icon, size: 16.sp, color: filled ? Colors.white : AppColorsTheme.textMainColor(context)),
        ),
      ),
    );
  }
}

/// "Your Cart is Empty" state with a "Browse Products" button.
class CartEmptyState extends StatelessWidget {
  final VoidCallback onBrowse;

  const CartEmptyState({super.key, required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(28.w),
              decoration: BoxDecoration(
                color: primaryOrange.withValues(alpha: isDark ? 0.15 : 0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: primaryOrange.withValues(alpha: isDark ? 0.3 : 0.2),
                  width: 6.w,
                  strokeAlign: BorderSide.strokeAlignOutside,
                ),
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                size: 64.sp,
                color: primaryOrange,
              ),
            ),
            UIHelper.verticalSpace(20.h),
            Text(
              'Your Cart is Empty',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w900,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
            UIHelper.verticalSpace(8.h),
            Text(
              'Explore wholesale products and add items to your cart to start ordering.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColorsTheme.textMutedColor(context),
                height: 1.4,
              ),
            ),
            UIHelper.verticalSpace(24.h),
            ElevatedButton.icon(
              onPressed: onBrowse,
              icon: Icon(Icons.explore_rounded, size: 18.sp),
              label: Text(
                'Browse Products',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryOrange,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom panel: subtotal, optional delivery fee, grand total, checkout button.
class CartSummaryPanel extends StatelessWidget {
  final int itemCount;
  final String subtotalText;
  final double deliveryFee;
  final String grandTotalText;
  final VoidCallback onCheckout;

  const CartSummaryPanel({
    super.key,
    required this.itemCount,
    required this.subtotalText,
    required this.deliveryFee,
    required this.grandTotalText,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final mainColor = AppColorsTheme.textMainColor(context);
    final labelStyle = TextStyle(
      fontSize: 13.sp,
      color: AppColorsTheme.textMutedColor(context),
    );
    final valueStyle = TextStyle(
      fontSize: 14.sp,
      fontWeight: FontWeight.bold,
      color: mainColor,
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = AppColorsTheme.borderColor(context);

    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 12.h),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
        border: Border(
          top: BorderSide(color: border),
          left: BorderSide(color: border),
          right: BorderSide(color: border),
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : textMain).withValues(alpha: isDark ? 0.45 : 0.10),
            blurRadius: 24.r,
            offset: Offset(0, -6.r),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 32.w,
                  height: 32.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: primaryOrange.withValues(alpha: isDark ? 0.18 : 0.10),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    Icons.receipt_long_rounded,
                    size: 17.sp,
                    color: primaryOrange,
                  ),
                ),
                UIHelper.horizontalSpace(10.w),
                Expanded(
                  child: Text(
                    'Order summary'.tr,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                      color: mainColor,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColorsTheme.innerCardBg(context),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: border),
                  ),
                  child: Text(
                    '$itemCount items',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ),
              ],
            ),
            UIHelper.verticalSpace(14.h),
            _CartSummaryRow(
              label: 'Subtotal'.tr,
              value: subtotalText,
              labelStyle: labelStyle,
              valueStyle: valueStyle,
            ),
            if (deliveryFee > 0) ...[
              UIHelper.verticalSpace(8.h),
              _CartSummaryRow(
                label: 'Delivery Fee'.tr,
                value: '৳ ${deliveryFee.toStringAsFixed(2)}',
                labelStyle: labelStyle,
                valueStyle: valueStyle,
              ),
            ],
            UIHelper.verticalSpace(12.h),
            // Grand total in a soft orange strip.
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: primaryOrange.withValues(alpha: isDark ? 0.12 : 0.06),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: primaryOrange.withValues(alpha: isDark ? 0.28 : 0.18)),
              ),
              child: _CartSummaryRow(
                label: 'Grand Total'.tr,
                value: grandTotalText,
                labelStyle: TextStyle(
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.w800,
                  color: mainColor,
                ),
                valueStyle: TextStyle(
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w900,
                  color: primaryOrange,
                ),
              ),
            ),
            UIHelper.verticalSpace(14.h),
            Container(
              width: double.infinity,
              height: 52.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                boxShadow: [
                  BoxShadow(
                    color: primaryOrange.withValues(alpha: 0.32),
                    blurRadius: 14.r,
                    offset: Offset(0, 5.r),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: onCheckout,
                icon: Icon(Icons.arrow_forward_rounded, size: 18.sp),
                label: Text(
                  'Proceed to Checkout',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle labelStyle;
  final TextStyle valueStyle;

  const _CartSummaryRow({
    required this.label,
    required this.value,
    required this.labelStyle,
    required this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: labelStyle)),
        UIHelper.horizontalSpace(8.w),
        Flexible(
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: valueStyle,
            ),
          ),
        ),
      ],
    );
  }
}

/// "Clear Cart" confirmation; [onConfirm] runs before the dialog closes.
class ClearCartDialog extends StatelessWidget {
  final BuildContext hostContext;
  final VoidCallback onConfirm;

  const ClearCartDialog({
    super.key,
    required this.hostContext,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext ctx) {
    final context = hostContext;

    return AlertDialog(
      backgroundColor: AppColorsTheme.cardBg(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      title: Text(
        'Clear Cart',
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: AppColorsTheme.textMainColor(context),
        ),
      ),
      content: Text(
        'Are you sure you want to remove all items from your cart?',
        style: TextStyle(
          fontSize: 13.sp,
          color: AppColorsTheme.textMutedColor(context),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(
            'Cancel',
            style: TextStyle(color: AppColorsTheme.textMutedColor(context)),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          onPressed: () {
            onConfirm();
            Navigator.pop(ctx);
          },
          child: const Text('Clear'),
        ),
      ],
    );
  }
}

/// Loading placeholder shaped like the cart list.
class CartShimmer extends StatelessWidget {
  const CartShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = CheckoutShimmerColors.of(context);

    return Shimmer.fromColors(
      baseColor: colors.base,
      highlightColor: colors.highlight,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        itemCount: 4,
        itemBuilder: (context, index) {
          return Container(
            margin: EdgeInsets.only(bottom: 14.h),
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              children: [
                Container(
                  width: 78.w,
                  height: 78.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                UIHelper.horizontalSpace(12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 140.w,
                        height: 14.h,
                        color: Colors.white,
                      ),
                      UIHelper.verticalSpace(8.h),
                      Container(width: 80.w, height: 12.h, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
