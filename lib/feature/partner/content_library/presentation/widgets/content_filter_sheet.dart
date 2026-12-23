import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../common_widget/gradient_button.dart';
import '../../../../../common_widget/pill_chip.dart';
import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../website/presentation/widgets/website_settings/settings_store_controls.dart' show SettingsSwitchRow;
import '../controllers/content_library_controller.dart';
import 'content_library_ui.dart';

/// Bottom sheet with the content library's filters: how recent the latest
/// release is, and new content only. They apply to the list as they are
/// picked; the button says how many products match and closes the sheet.
class ContentFilterSheet extends StatelessWidget {
  const ContentFilterSheet({super.key});

  /// Opens the sheet on the [ContentLibraryController] above [context].
  static Future<void> show(BuildContext context) {
    final controller = context.read<ContentLibraryController>();
    FocusScope.of(context).unfocus();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColorsTheme.cardBg(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (_) => ChangeNotifierProvider.value(value: controller, child: const ContentFilterSheet()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ContentLibraryController>();
    final main = AppColorsTheme.textMainColor(context);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColorsTheme.borderColor(context),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            UIHelper.verticalSpace(8.h),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Filters'.tr,
                    style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w900, color: main),
                  ),
                ),
                TextButton(
                  onPressed: c.hasSheetFilters ? c.resetSheetFilters : null,
                  style: TextButton.styleFrom(foregroundColor: primaryOrange),
                  child: Text('Reset'.tr, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            UIHelper.verticalSpace(6.h),
            Text(
              'Latest release'.tr,
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: main),
            ),
            UIHelper.verticalSpace(10.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                for (final release in ContentRelease.values)
                  SizedBox(
                    height: 38.h,
                    child: PillChip(
                      label: release.label.tr,
                      isSelected: c.release == release,
                      onTap: () => c.setRelease(release),
                    ),
                  ),
              ],
            ),
            Divider(height: 32.h, color: AppColorsTheme.borderColor(context)),
            SettingsSwitchRow(
              icon: Icons.auto_awesome_outlined,
              color: infoBlue,
              title: 'New content only'.tr,
              subtitle: 'Hide products with nothing new.'.tr,
              value: c.onlyNew,
              busy: false,
              onChanged: c.setOnlyNew,
            ),
            UIHelper.verticalSpace(20.h),
            GradientButton(
              label: 'Show @products'.trParams({'products': ContentLibraryUi.productCount(c.products.length)}),
              height: 48.h,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
