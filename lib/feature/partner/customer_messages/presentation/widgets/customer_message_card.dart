import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../model/customer_message_model.dart';

class CustomerMessageCard extends StatelessWidget {
  final CustomerMessageModel message;
  final Color accentColor;
  final VoidCallback onTap;

  const CustomerMessageCard({
    super.key,
    required this.message,
    this.accentColor = primaryOrange,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AccentStripCard(
      accentColor: message.unreadCount > 0 ? accentColor : AccentStripCard.neutralOf(context),
      radius: 16,
      padding: EdgeInsets.all(14.w),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: primaryOrange.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              message.customerName.isNotEmpty ? message.customerName.substring(0, 1).toUpperCase() : 'C',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w900,
                color: primaryOrange,
              ),
            ),
          ),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        message.customerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColorsTheme.textMainColor(context),
                        ),
                      ),
                    ),
                    Text(
                      _formatTime(message.timestamp),
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColorsTheme.textMutedColor(context),
                      ),
                    ),
                  ],
                ),
                UIHelper.verticalSpace(3.h),
                Text(
                  message.customerPhone,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
                UIHelper.verticalSpace(6.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        message.lastMessage,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: message.unreadCount > 0 ? FontWeight.w800 : FontWeight.w500,
                          color: AppColorsTheme.textMainColor(context),
                        ),
                      ),
                    ),
                    if (message.unreadCount > 0) ...[
                      UIHelper.horizontalSpace(8.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          color: primaryOrange,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          '${message.unreadCount}',
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (now.difference(dt).inDays == 0) {
      final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      final minute = dt.minute.toString().padLeft(2, '0');
      return '$hour:$minute $ampm';
    }
    return '${dt.day} ${_monthName(dt.month)}';
  }

  String _monthName(int m) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[m - 1];
  }
}
