import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';

/// Segmented order type switcher styled like invoice tabs.
class OrderTabChips extends StatelessWidget {
  final String selectedTypeTab;
  final Function(String type) onTabChanged;

  const OrderTabChips({
    super.key,
    required this.selectedTypeTab,
    required this.onTabChanged,
  });

  /// (type sent to the API, chip label key).
  static const List<(String, String)> _tabs = [
    ('all', 'All Orders'),
    ('store', 'Store Orders'),
    ('stores', 'Connected Stores'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      // A raised track, like the dashboard cards.
      child: Container(
        height: 42.h,
        padding: EdgeInsets.all(4.w),
        decoration: DashboardCardDecoration.home(context, radius: 21),
        child: Row(
          children: [
            for (final (value, label) in _tabs)
              Expanded(
                child: GestureDetector(
                  onTap: () => onTabChanged(value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    alignment: Alignment.center,
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    decoration: BoxDecoration(
                      gradient: selectedTypeTab == value
                          ? const LinearGradient(
                              colors: [secondaryOrange, primaryOrange],
                            )
                          : null,
                      borderRadius: BorderRadius.circular(17.r),
                      boxShadow: selectedTypeTab == value
                          ? [
                              BoxShadow(
                                color: primaryOrange.withValues(alpha: 0.30),
                                blurRadius: 8.r,
                                offset: Offset(0, 3.r),
                              ),
                            ]
                          : null,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label.tr,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          fontWeight: selectedTypeTab == value
                              ? FontWeight.bold
                              : FontWeight.w600,
                          color: selectedTypeTab == value
                              ? Colors.white
                              : AppColorsTheme.textMutedColor(context),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
