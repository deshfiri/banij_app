import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/toast.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../providers/coupon_provider.dart';
import '../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../model/website_coupon_model.dart';
import 'controllers/new_coupon_controller.dart';
import 'widgets/new_coupon/new_coupon_bar.dart';
import 'widgets/new_coupon/new_coupon_discount_fields.dart';
import 'widgets/new_coupon/new_coupon_limit_fields.dart';
import 'widgets/new_coupon/new_coupon_summary.dart';
import 'widgets/website_settings/settings_section.dart';

/// Create a coupon, or edit [coupon], in three section cards: Discount,
/// Limits and a Summary that previews it. Saves to [CouponProvider]; the
/// form's own state lives in [NewCouponController].
class NewCouponScreen extends StatelessWidget {
  /// The coupon to edit; null to create one.
  final WebsiteCouponModel? coupon;

  const NewCouponScreen({super.key, this.coupon});

  /// The saved coupon, or null when cancelled.
  static Future<WebsiteCouponModel?> open(BuildContext context, {WebsiteCouponModel? coupon}) {
    return Navigator.push<WebsiteCouponModel>(
      context,
      MaterialPageRoute(builder: (_) => NewCouponScreen(coupon: coupon)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NewCouponController(coupon: coupon),
      child: const _NewCouponView(),
    );
  }
}

/// The page. Stateful only to keep the form's key across rebuilds.
class _NewCouponView extends StatefulWidget {
  const _NewCouponView();

  @override
  State<_NewCouponView> createState() => _NewCouponViewState();
}

class _NewCouponViewState extends State<_NewCouponView> {
  final _formKey = GlobalKey<FormState>();

  /// Saves the coupon and closes, or scrolls to the first field to fix.
  Future<void> _save() async {
    final invalid = _formKey.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      Scrollable.ensureVisible(
        invalid.first.context,
        alignment: 0.3,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    final c = context.read<NewCouponController>();
    final coupon = c.build();

    try {
      final savedModel = await context.read<CouponProvider>().saveApiCoupon(coupon, isEditing: c.isEditing);
      if (!mounted) return;
      await _showSuccessDialog(context, code: savedModel?.code ?? coupon.code, isEditing: c.isEditing);
      if (mounted) Navigator.pop(context, savedModel ?? coupon);
    } catch (e) {
      ToastUtil.showErrorMessage(e.toString());
    }
  }

  Future<void> _showSuccessDialog(BuildContext context, {required String code, required bool isEditing}) {
    final titleText = (isEditing ? 'Coupon Updated' : 'Coupon Created').tr;
    final messageText = (isEditing ? 'Coupon @code updated successfully.' : 'Coupon @code created successfully.').trParams({'code': code});

    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => GestureDetector(
        onTap: () => Navigator.pop(ctx),
        child: AlertDialog(
          backgroundColor: AppColorsTheme.cardBg(ctx),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: successGreen.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_circle_rounded, color: successGreen, size: 38.sp),
              ),
              UIHelper.verticalSpace(14.h),
              Text(
                titleText,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(ctx),
                ),
              ),
              UIHelper.verticalSpace(6.h),
              Text(
                messageText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColorsTheme.textMutedColor(ctx),
                ),
              ),
              UIHelper.verticalSpace(18.h),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryOrange,
                  foregroundColor: Colors.white,
                  minimumSize: Size(120.w, 40.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                ),
                child: Text('OK'.tr, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget get _gap => UIHelper.verticalSpace(14.h);

  @override
  Widget build(BuildContext context) {
    final isEditing = context.read<NewCouponController>().isEditing;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        bottomNavigationBar: NewCouponBar(
          saveLabel: (isEditing ? 'Save changes' : 'Create coupon').tr,
          onCancel: () => Navigator.pop(context),
          onSave: _save,
        ),
        body: Column(
          children: [
            HeroPageHeader(
              title: (isEditing ? 'Edit coupon' : 'New coupon').tr,
              subtitle: 'Create, manage & track discount offers'.tr,
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              // Not a lazy list: every field stays built so the form checks them all.
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SettingsSection(
                        accentColor: AccentStripCard.accentAt(0),
                        icon: Icons.local_offer_outlined,
                        color: primaryOrange,
                        title: 'Discount'.tr,
                        subtitle: 'The code customers enter and what it takes off.'.tr,
                        child: const NewCouponDiscountFields(),
                      ),
                      _gap,
                      SettingsSection(
                        accentColor: AccentStripCard.accentAt(1),
                        icon: Icons.tune_rounded,
                        color: infoBlue,
                        title: 'Limits'.tr,
                        subtitle: 'When it runs and how often it can be used.'.tr,
                        child: const NewCouponLimitFields(),
                      ),
                      _gap,
                      SettingsSection(
                        accentColor: AccentStripCard.accentAt(2),
                        icon: Icons.receipt_long_outlined,
                        color: successGreen,
                        title: 'Summary'.tr,
                        subtitle: 'How the coupon looks and works.'.tr,
                        child: const NewCouponSummary(),
                      ),
                    ],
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
