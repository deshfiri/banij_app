import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../common_widget/accent_bar_card.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';

/// Shown when the account has no saved addresses.
class AddressEmptyState extends StatelessWidget {
  /// The partner's hint; the supplier screen passes its own.
  static const String partnerMessage =
      'Add your business, operational or shipping address so orders and invoices go to the right place.';

  /// The hint under the title: which addresses to add, and why.
  final String message;
  final VoidCallback onAdd;

  const AddressEmptyState({super.key, this.message = partnerMessage, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return AccentBarCard(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 30.h),
      child: Column(
        children: [
          const GradientIconTile(
            icon: Icons.add_location_alt_rounded,
            size: 64,
          ),
          UIHelper.verticalSpace(16.h),
          Text(
            'No addresses yet',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
              color: AppColorsTheme.textMainColor(context),
            ),
          ),
          UIHelper.verticalSpace(6.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5.sp,
              height: 1.4,
              color: AppColorsTheme.textMutedColor(context),
            ),
          ),
          UIHelper.verticalSpace(16.h),

          // OutlinedButton.icon(
          //   onPressed: onAdd,
          //   icon: Icon(Icons.add_rounded, size: 17.sp),
          //   label: Text(
          //     'Add your first address',
          //     style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
          //   ),
          //   style: OutlinedButton.styleFrom(
          //     foregroundColor: primaryOrange,
          //     backgroundColor: primaryOrange.withValues(alpha: 0.06),
          //     side: BorderSide(color: primaryOrange.withValues(alpha: 0.5)),
          //     minimumSize: Size(0, 42.h),
          //     padding: EdgeInsets.symmetric(horizontal: 18.w),
          //     shape: RoundedRectangleBorder(
          //       borderRadius: BorderRadius.circular(24.r),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
