import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../../model/website_order_models.dart';
import '../partner_ui.dart';

/// What happened to the order, newest first (the storefront's timeline and
/// the staff history together).
class OrderActivityCard extends StatelessWidget {
  final WebsiteOrderDetail order;

  const OrderActivityCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final events = order.activity.take(12).toList();
    final muted = AppColorsTheme.textMutedColor(context);

    return PartnerSectionCard(
      accentColor: AccentStripCard.neutralOf(context),
      child: Column(
        children: [
          for (var i = 0; i < events.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 18.w,
                    child: Column(
                      children: [
                        UIHelper.verticalSpace(2.h),
                        Container(
                          width: 12.w,
                          height: 12.w,
                          decoration: BoxDecoration(
                            color: i == 0 ? primaryOrange : AppColorsTheme.cardBg(context),
                            shape: BoxShape.circle,
                            border: Border.all(color: i == 0 ? primaryOrange : muted.withValues(alpha: 0.5), width: 2),
                          ),
                        ),
                        if (i < events.length - 1)
                          Expanded(child: Container(width: 2, color: AppColorsTheme.borderColor(context))),
                      ],
                    ),
                  ),
                  UIHelper.horizontalSpace(10.w),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: i < events.length - 1 ? 14.h : 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  events[i].label,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: i == 0 ? FontWeight.w900 : FontWeight.w700,
                                    color: AppColorsTheme.textMainColor(context),
                                  ),
                                ),
                              ),
                              UIHelper.horizontalSpace(8.w),
                              Text(PartnerUi.dateTime(events[i].at), style: TextStyle(fontSize: 10.5.sp, color: muted)),
                            ],
                          ),
                          if (events[i].note != null || events[i].actor != null) ...[
                            UIHelper.verticalSpace(2.h),
                            Text(
                              [?events[i].note, ?events[i].actor].join(' · '),
                              style: TextStyle(fontSize: 11.5.sp, height: 1.35, color: muted),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
