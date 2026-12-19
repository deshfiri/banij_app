import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../model/supplier_listing_batch_model.dart';

/// What the supplier is asked before a batch or one of its products is
/// archived. Each returns true when confirmed.
abstract final class SupplierBatchDialogs {
  /// "Remove product?" for [item].
  static Future<bool> confirmRemoveItem(
    BuildContext context,
    SupplierListingBatchItem item,
  ) => _confirm(
    context,
    title: 'supplier_batch_item_remove'.tr,
    message: 'supplier_batch_item_remove_confirmation'.trParams({
      'name': item.name,
    }),
    confirmLabel: 'supplier_batch_item_remove'.tr,
  );

  /// "Archive batch?".
  static Future<bool> confirmArchiveBatch(BuildContext context) => _confirm(
    context,
    title: 'supplier_batch_archive'.tr,
    message: 'supplier_batch_archive_confirmation'.tr,
    confirmLabel: 'supplier_batch_archive'.tr,
  );

  /// [title] and [message] with Cancel and a red [confirmLabel].
  static Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(confirmLabel, style: const TextStyle(color: errorRed)),
          ),
        ],
      ),
    );
    return confirmed == true;
  }
}
