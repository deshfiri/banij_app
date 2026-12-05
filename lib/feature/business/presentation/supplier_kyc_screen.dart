import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/gradient_button.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../common_widget/hero_shell.dart';
import '../../../constants/color.dart';
import '../../../helpers/all_routes.dart';
import '../../../helpers/ui_helpers.dart';
import '../model/kyc_detail_model.dart';
import 'controllers/supplier_kyc_controller.dart';
import 'widgets/supplier_kyc/supplier_kyc_widgets.dart';

/// Application & KYC details (Operations › KYC): the standard header with
/// the round's status pill, the reviewer's feedback, the documents
/// supplied, and either a read-only note (with a reviewer, or approved) or
/// a button to open the application form. Pass a [controller] to drive it
/// from outside (tests); otherwise it creates one and loads on open.
class SupplierKycScreen extends StatelessWidget {
  final SupplierKycController? controller;

  const SupplierKycScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(value: controller, child: const _SupplierKycView());
    }
    return ChangeNotifierProvider(
      create: (_) => SupplierKycController()..refresh(),
      child: const _SupplierKycView(),
    );
  }
}

class _SupplierKycView extends StatelessWidget {
  const _SupplierKycView();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierKycController>();
    final detail = controller.detail;
    final statusLabel = detail?.statusLabel ?? '';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'application_and_kyc_title'.tr,
              subtitle: 'kyc_header_desc'.tr,
              badge: statusLabel.isEmpty
                  ? null
                  : HeroStatusPill(
                      label: statusLabel,
                      tone: detail!.statusTone.isNotEmpty ? detail.statusTone : detail.status,
                    ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                backgroundColor: AppColorsTheme.cardBg(context),
                onRefresh: controller.refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
                  children: _body(context, controller),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context, SupplierKycController controller) {
    final detail = controller.detail;
    if (detail == null) {
      final error = controller.error;
      if (controller.isLoading || error == null) return const [SupplierKycSkeleton()];
      return [
        SizedBox(
          height: 260.h,
          child: EmptyStateWidget(
            icon: Icons.error_outline_rounded,
            message: 'kyc_details_load_error'.tr,
            subtitle: error.isEmpty ? null : error,
          ),
        ),
        Center(
          child: TextButton.icon(
            onPressed: controller.refresh,
            style: TextButton.styleFrom(foregroundColor: primaryOrange),
            icon: const Icon(Icons.refresh_rounded),
            label: Text('retry'.tr),
          ),
        ),
      ];
    }
    return _details(context, detail);
  }

  List<Widget> _details(BuildContext context, KycDetailModel detail) {
    return [
      if (detail.feedback.isNotEmpty) ...[
        SupplierKycSection(
          title: 'kyc_reviewer_feedback'.tr,
          child: SupplierKycFeedbackText(feedback: detail.feedback),
        ),
        UIHelper.verticalSpace(16.h),
      ],
      SupplierKycSection(
        title: 'kyc_documents_title'.tr,
        child: SupplierKycDocumentList(documents: detail.documents),
      ),
      UIHelper.verticalSpace(18.h),
      if (detail.isEditable)
        GradientButton(
          label: 'open_application'.tr,
          trailingIcon: Icons.arrow_forward_rounded,
          height: 46.h,
          fontSize: 14.sp,
          onPressed: () => Navigator.pushNamed(context, Routes.kycVerificationScreen),
        )
      else
        const SupplierKycReadOnlyNote(),
    ];
  }
}
