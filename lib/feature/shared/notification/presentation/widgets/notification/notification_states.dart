import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';

/// Count of notifications and "Mark all as read" (a tick once all are read).
class NotificationsSummary extends StatelessWidget {
  final int count;
  final int unreadCount;
  final VoidCallback? onMarkAllRead;

  const NotificationsSummary({
    super.key,
    required this.count,
    required this.unreadCount,
    required this.onMarkAllRead,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(9.w),
            decoration: BoxDecoration(
              color: primaryOrange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.notifications_active_outlined, size: 20.sp, color: primaryOrange),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'recent_notifications'.tr,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  '$count ${'notifications'.tr.toLowerCase()}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ],
            ),
          ),
          if (onMarkAllRead != null)
            TextButton.icon(
              onPressed: onMarkAllRead,
              icon: Icon(Icons.done_all_rounded, size: 15.sp),
              label: Text(
                'mark_all_read'.tr,
                style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w800),
              ),
              style: TextButton.styleFrom(
                foregroundColor: primaryOrange,
                backgroundColor: primaryOrange.withValues(alpha: 0.1),
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                minimumSize: Size(0, 32.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
              ),
            )
          else if (unreadCount == 0)
            Icon(Icons.done_all_rounded, color: primaryOrange, size: 20.sp),
        ],
      ),
    );
  }
}

/// Shown under the "Unread" filter when everything has been read.
class NotificationsAllCaughtUp extends StatelessWidget {
  const NotificationsAllCaughtUp({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 40.h),
      child: Column(
        children: [
          Icon(Icons.mark_email_read_outlined, size: 40.sp, color: primaryOrange),
          SizedBox(height: 12.h),
          Text(
            'all_caught_up'.tr,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'no_unread_notifications'.tr,
            style: TextStyle(fontSize: 12.5.sp, color: AppColorsTheme.textMutedColor(context)),
          ),
        ],
      ),
    );
  }
}

/// No notifications at all.
class NotificationsEmpty extends StatelessWidget {
  const NotificationsEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 56.h, horizontal: 20.w),
      child: Column(
        children: [
          Container(
            width: 84.w,
            height: 84.w,
            decoration: BoxDecoration(
              color: primaryOrange.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              color: primaryOrange,
              size: 38.sp,
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            'no_notifications'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'notification_empty_description'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.sp,
              height: 1.5,
              color: AppColorsTheme.textMutedColor(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// The first load failed: why, and Retry.
class NotificationsError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const NotificationsError({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 48.h, horizontal: 12.w),
      child: Column(
        children: [
          Icon(
            Icons.cloud_off_rounded,
            color: AppColorsTheme.textMutedColor(context),
            size: 42.sp,
          ),
          SizedBox(height: 14.h),
          Text(
            message.isEmpty ? 'notification_load_error'.tr : message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColorsTheme.textMutedColor(context),
            ),
          ),
          SizedBox(height: 12.h),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text('retry'.tr),
          ),
        ],
      ),
    );
  }
}

/// A refresh failed while an older list is still shown.
class NotificationsInlineError extends StatelessWidget {
  final String message;

  const NotificationsInlineError({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: primaryOrange, size: 18.sp),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message.isEmpty ? 'notification_load_error'.tr : message,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColorsTheme.textMutedColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
