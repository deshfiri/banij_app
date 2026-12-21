import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/all_routes.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/order_model.dart';
import '../../../../../../common_widget/payment_status_badge.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import 'order_status_style.dart';

/// Order card in the orders list: number, date, status pill, total, and the
/// cancel (store tab) / view actions.
class OrderItemCard extends StatelessWidget {
  final OrderItemModel order;
  final bool isStoreTab;
  final Function(String orderId) onCancelTap;

  const OrderItemCard({
    super.key,
    required this.order,
    this.isStoreTab = false,
    required this.onCancelTap,
  });

  /// Opens this order's detail screen.
  void _openDetail(BuildContext context) {
    final targetId = order.id?.toString() ?? order.orderNumber ?? '1';
    Navigator.pushNamed(context, Routes.orderDetailScreen, arguments: targetId);
  }

  void _cancel() {
    final targetId = order.id?.toString() ?? order.orderNumber ?? '';
    if (targetId.isNotEmpty) onCancelTap(targetId);
  }

  /// Total as text, whether the API sent a Map {amount, currency, formatted} or a String/number.
  String _displayTotal(String currency) {
    String totalText = '0.00';
    final totalVal = order.total;
    if (totalVal is Map) {
      totalText =
          totalVal['formatted']?.toString() ??
          totalVal['amount']?.toString() ??
          '0.00';
    } else if (totalVal != null) {
      totalText = totalVal.toString();
    }
    return totalText.startsWith('৳') || totalText.startsWith(currency)
        ? totalText
        : '$currency $totalText';
  }

  @override
  Widget build(BuildContext context) {
    final orderId = order.orderNumber ?? 'ORD-${order.id ?? 1}';
    final status = order.status ?? 'Pending';
    final currency = order.currency ?? '৳';
    final date = order.createdAt ?? 'Recent';
    final canCancel = isStoreTab && !status.toLowerCase().contains('cancel');
    final statusStyle = OrderStatusStyle.of(status);
    final clientName =
        order.addresses?.billing?.contactName ??
        order.placedBy ??
        'Customer'.tr;
    final muted = AppColorsTheme.textMutedColor(context);
    final radius = BorderRadius.circular(18.r);

    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: DecoratedBox(
        decoration: DashboardCardDecoration.home(context, radius: 18),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _openDetail(context),
              child: Container(
                // Status accent down the left edge.
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: statusStyle.foreground, width: 4.w),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(12.w, 14.h, 14.w, 14.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const _OrderBadge(),
                        UIHelper.horizontalSpace(10.w),
                        Expanded(
                          child: Text(
                            orderId,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.1,
                              color: AppColorsTheme.textMainColor(context),
                            ),
                          ),
                        ),
                        UIHelper.horizontalSpace(8.w),
                        // Capped so a long status never pushes out the number.
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 140.w),
                          child: OrderStatusPill(status: status),
                        ),
                      ],
                    ),
                    UIHelper.verticalSpace(12.h),
                    _CustomerRow(
                      name: clientName,
                      date: date,
                      paymentState: order.paymentState,
                    ),
                    UIHelper.verticalSpace(12.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Amount'.tr,
                                style: TextStyle(
                                  fontSize: 10.5.sp,
                                  color: muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              UIHelper.verticalSpace(2.h),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  _displayTotal(currency),
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 17.sp,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.3,
                                    color: primaryOrange,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (canCancel) ...[
                          _CancelButton(onTap: _cancel),
                          UIHelper.horizontalSpace(8.w),
                        ],
                        _ViewOrderButton(onTap: () => _openDetail(context)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Orange gradient receipt tile at the start of each order card.
class _OrderBadge extends StatelessWidget {
  const _OrderBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40.w,
      height: 40.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [secondaryOrange, primaryOrange],
        ),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: 0.28),
            blurRadius: 10.r,
            offset: Offset(0, 4.r),
          ),
        ],
      ),
      child: Icon(
        Icons.receipt_long_rounded,
        color: Colors.white,
        size: 20.sp,
      ),
    );
  }
}

/// The customer's name and the order date in a soft inner panel, with the
/// payment badge.
class _CustomerRow extends StatelessWidget {
  final String name;
  final String date;
  final String? paymentState;

  const _CustomerRow({
    required this.name,
    required this.date,
    required this.paymentState,
  });

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: AppColorsTheme.innerCardBg(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColorsTheme.borderColor(context).withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 30.w,
            height: 30.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColorsTheme.cardBg(context),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.person_outline_rounded, size: 16.sp, color: muted),
          ),
          UIHelper.horizontalSpace(9.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                UIHelper.verticalSpace(2.h),
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 10.sp, color: muted),
                    UIHelper.horizontalSpace(4.w),
                    Expanded(
                      child: Text(
                        'Placed on @date'.trParams({'date': date}),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                          color: muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (paymentState != null) ...[
            UIHelper.horizontalSpace(8.w),
            PaymentStatusBadge(rawStatus: paymentState, compact: true),
          ],
        ],
      ),
    );
  }
}

class _CancelButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CancelButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 34.h,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: errorRed.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: errorRed.withValues(alpha: 0.5)),
        ),
        child: Text(
          'Cancel Order'.tr,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w800,
            color: errorRed,
          ),
        ),
      ),
    );
  }
}

/// Small orange "View order →" button with a soft orange glow.
class _ViewOrderButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ViewOrderButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withValues(alpha: 0.30),
            blurRadius: 10.r,
            offset: Offset(0, 4.r),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(Icons.arrow_forward_rounded, size: 12.sp),
        label: Text(
          'View order'.tr,
          style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryOrange,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
