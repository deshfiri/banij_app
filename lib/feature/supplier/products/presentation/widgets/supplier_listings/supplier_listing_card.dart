import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_listing_model.dart';

/// One listing request in the list: product name, status pill, reference
/// and the day it was last updated; tapping it calls [onTap].
class SupplierListingCard extends StatelessWidget {
  final SupplierListingModel listing;
  final VoidCallback onTap;

  const SupplierListingCard({
    super.key,
    required this.listing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _statusColor(
      context,
      listing.status,
      listing.statusLabel,
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColorsTheme.cardBg(context),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: isDark
                ? darkCardBorderColor
                : primaryOrange.withValues(alpha: 0.22),
            width: 1.w,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryOrange.withValues(alpha: isDark ? 0.08 : 0.05),
              blurRadius: 10.r,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 4.w, color: primaryOrange),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 14.w, 14.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          listing.productName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColorsTheme.textMainColor(context),
                          ),
                        ),
                      ),
                      UIHelper.horizontalSpace(8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          listing.statusLabel,
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  UIHelper.verticalSpace(10.h),
                  Wrap(
                    spacing: 12.w,
                    runSpacing: 8.h,
                    children: [
                      _ListingMeta(
                        icon: Icons.tag_rounded,
                        label: listing.reference.isEmpty
                            ? '—'
                            : listing.reference,
                      ),
                      _ListingMeta(
                        icon: Icons.schedule_rounded,
                        label: _formatUpdated(listing.updatedAt),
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

  Color _statusColor(BuildContext context, String status, String label) {
    final key = '${status}_$label'.toLowerCase();
    if (key.contains('approved') || key.contains('active')) {
      return successGreen;
    }
    if (key.contains('reject') || key.contains('suspend')) {
      return errorRed;
    }
    if (key.contains('draft')) {
      return AppColorsTheme.textMutedColor(context);
    }
    return warningYellow;
  }

  String _formatUpdated(String raw) {
    final date = DateTime.tryParse(raw);
    if (date == null) return raw.isEmpty ? '—' : raw;
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

/// An orange icon with a muted label (reference, updated day).
class _ListingMeta extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ListingMeta({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.sp, color: primaryOrange),
        UIHelper.horizontalSpace(5.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w700,
            color: AppColorsTheme.textMutedColor(context),
          ),
        ),
      ],
    );
  }
}
