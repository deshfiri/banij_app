import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/website_settings_models.dart';

/// Store controls section: COD SMS confirmation and maintenance mode, both
/// applied as soon as they are switched.
///
/// SMS: cash-on-delivery customers confirm with a code at checkout. When the
/// platform has locked it, the switch shows what customers actually get
/// (`effective`) and cannot be changed.
class SettingsStoreControls extends StatelessWidget {
  final SmsVerificationSetting sms;
  final bool smsBusy;
  final ValueChanged<bool> onSmsChanged;
  final bool inMaintenance;
  final String? maintenanceMessage;
  final bool maintenanceBusy;
  final ValueChanged<bool> onMaintenanceChanged;

  const SettingsStoreControls({
    super.key,
    required this.sms,
    required this.smsBusy,
    required this.onSmsChanged,
    required this.inMaintenance,
    required this.maintenanceMessage,
    required this.maintenanceBusy,
    required this.onMaintenanceChanged,
  });

  @override
  Widget build(BuildContext context) {
    final locked = sms.locked;
    final smsOn = locked ? sms.effective : sms.enabled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSwitchRow(
          icon: Icons.sms_outlined,
          color: successGreen,
          title: 'Order confirmation by SMS'.tr,
          subtitle: 'Cash-on-delivery customers confirm their order with a code sent by SMS at checkout.'.tr,
          value: smsOn,
          busy: smsBusy,
          onChanged: locked ? null : onSmsChanged,
        ),
        if (locked) ...[
          UIHelper.verticalSpace(10.h),
          _Note(
            icon: Icons.lock_outline_rounded,
            color: infoBlue,
            text: (smsOn
                    ? 'The platform has turned this on for every shop. Customers confirm by SMS.'
                    : 'The platform has turned this off for every shop. Customers do not confirm by SMS.')
                .tr,
          ),
        ],
        Divider(height: 28.h, color: AppColorsTheme.borderColor(context)),
        SettingsSwitchRow(
          icon: Icons.construction_rounded,
          color: infoBlue,
          title: 'Maintenance mode'.tr,
          subtitle: inMaintenance
              ? 'Your storefront shows a maintenance page.'.tr
              : 'While on, visitors see a maintenance page instead of your storefront.'.tr,
          value: inMaintenance,
          busy: maintenanceBusy,
          onChanged: onMaintenanceChanged,
        ),
        if (inMaintenance && maintenanceMessage != null) ...[
          UIHelper.verticalSpace(10.h),
          _Note(icon: Icons.format_quote_rounded, color: infoBlue, text: maintenanceMessage!),
        ],
      ],
    );
  }
}

/// Tinted icon, title and explanation, with a switch (or a spinner while
/// [busy]). A null [onChanged] disables the switch.
class SettingsSwitchRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool value;
  final bool busy;
  final ValueChanged<bool>? onChanged;

  const SettingsSwitchRow({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.busy,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38.w,
          height: 38.w,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(11.r)),
          child: Icon(icon, size: 19.sp, color: color),
        ),
        UIHelper.horizontalSpace(12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
              ),
              UIHelper.verticalSpace(3.h),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11.5.sp, height: 1.35, color: AppColorsTheme.textMutedColor(context)),
              ),
            ],
          ),
        ),
        UIHelper.horizontalSpace(8.w),
        if (busy)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: SizedBox.square(
              dimension: 22.sp,
              child: const CircularProgressIndicator(strokeWidth: 2, color: primaryOrange),
            ),
          )
        else
          Switch.adaptive(value: value, activeTrackColor: primaryOrange, onChanged: onChanged),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _Note({required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16.sp, color: color),
          UIHelper.horizontalSpace(8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 11.5.sp, height: 1.35, color: AppColorsTheme.textMainColor(context)),
            ),
          ),
        ],
      ),
    );
  }
}
