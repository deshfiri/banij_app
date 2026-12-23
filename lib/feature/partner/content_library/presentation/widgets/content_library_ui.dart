import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../website/presentation/widgets/partner_ui.dart';
import '../../model/content_product_model.dart';

/// Icons and wording shared by the content library's widgets.
abstract final class ContentLibraryUi {
  static IconData icon(ContentType type) => switch (type) {
        ContentType.video => Icons.play_circle_outline_rounded,
        ContentType.poster => Icons.wallpaper_rounded,
        ContentType.image => Icons.image_outlined,
        ContentType.text => Icons.notes_rounded,
        ContentType.link => Icons.link_rounded,
      };

  /// "1 product", "4 products".
  static String productCount(int count) =>
      count == 1 ? '1 product'.tr : '@count products'.trParams({'count': '$count'});

  /// "Today", "Yesterday", then the date.
  static String releaseDate(DateTime value) {
    final today = DateUtils.dateOnly(DateTime.now());
    return switch (DateUtils.dateOnly(value.toLocal())) {
      final day when day == today => 'today'.tr,
      final day when day == DateUtils.addDaysToDate(today, -1) => 'yesterday'.tr,
      _ => PartnerUi.date(value),
    };
  }
}
