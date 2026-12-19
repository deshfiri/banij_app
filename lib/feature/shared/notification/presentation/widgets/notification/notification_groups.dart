import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../providers/notification_provider.dart';
import 'notification_tile.dart';

/// Tiles under "Today / Yesterday / Earlier" headers. Without any
/// parseable timestamps the headers would say nothing, so the list is flat.
/// Returned as list children so a long list still builds lazily.
List<Widget> notificationGroupedTiles(
  List<NotificationItem> items, {
  required ValueChanged<NotificationItem> onTap,
}) {
  Widget tile(NotificationItem item) => NotificationTile(
        key: ValueKey(item.id),
        item: item,
        onTap: () => onTap(item),
      );

  if (items.every((n) => n.createdAt == null)) return [for (final item in items) tile(item)];

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  // Calendar arithmetic (not Duration) so DST days are still one day.
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  final groups = <String, List<NotificationItem>>{'today'.tr: [], 'yesterday'.tr: [], 'earlier'.tr: []};
  for (final item in items) {
    final date = item.createdAt;
    final day = date == null ? null : DateTime(date.year, date.month, date.day);
    final key = day == null || day.isBefore(yesterday)
        ? 'earlier'.tr
        : (day.isBefore(today) ? 'yesterday'.tr : 'today'.tr);
    groups[key]!.add(item);
  }

  return [
    for (final MapEntry(key: label, value: group) in groups.entries)
      if (group.isNotEmpty) ...[
        NotificationSectionHeader(label: label, count: group.length),
        for (final item in group) tile(item),
        SizedBox(height: 8.h),
      ],
  ];
}
