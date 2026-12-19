import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/empty_state_widget.dart';
import '../../../../common_widget/gradient_button.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/hero_shell.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/ui_helpers.dart';
import '../model/supplier_kyc_model.dart';
import 'controllers/supplier_kyc_controller.dart';
import 'widgets/supplier_kyc/supplier_kyc_history_list.dart';
import 'widgets/supplier_kyc/supplier_kyc_requirement_list.dart';
import 'widgets/supplier_kyc/supplier_kyc_ui.dart';
import 'widgets/supplier_kyc/supplier_kyc_widgets.dart';

/// Application & KYC details (Operations › KYC), from `GET /supplier/kyc`:
/// the standard header with the round's status pill, the reviewer's
/// feedback, what is still asked (while the round can change), the
/// documents given and when they were submitted, then either a read-only
/// note (with a reviewer, or decided) or a button to open the application
/// form, and earlier rounds with their decisions. Pass a [controller] to
/// drive it from outside (tests); otherwise it creates one and loads on
/// open.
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
    final round = controller.kyc?.round;
    final statusLabel = round?.statusLabel ?? '';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'application_and_kyc_title'.tr,
              subtitle: 'kyc_header_desc'.tr,
              badge: statusLabel.isEmpty
                  ? null
                  : HeroStatusPill(label: statusLabel, tone: SupplierKycUi.tone(round!.status)),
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
    final kyc = controller.kyc;
    if (kyc == null) {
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
    return _details(context, kyc);
  }

  List<Widget> _details(BuildContext context, SupplierKycData kyc) {
    final round = kyc.round;
    final note = round.decisionNote;
    final submitted = round.submittedAt;
    final previous = kyc.previousRounds;
    return [
      if (note != null) ...[
        SupplierKycSection(
          title: 'kyc_reviewer_feedback'.tr,
          child: SupplierKycFeedbackText(feedback: note),
        ),
        UIHelper.verticalSpace(16.h),
      ],
      if (round.isEditable && kyc.requirements.isNotEmpty) ...[
        SupplierKycSection(
          title: 'kyc_what_we_need'.tr,
          child: SupplierKycRequirementList(requirements: kyc.requirements),
        ),
        UIHelper.verticalSpace(16.h),
      ],
      SupplierKycSection(
        title: 'kyc_documents_title'.tr,
        trailing: submitted == null ? null : 'kyc_submitted_on'.trParams({'date': SupplierKycUi.date(submitted)}),
        child: SupplierKycDocumentList(documents: round.documents),
      ),
      UIHelper.verticalSpace(18.h),
      if (round.isEditable)
        GradientButton(
          label: 'open_application'.tr,
          trailingIcon: Icons.arrow_forward_rounded,
          height: 46.h,
          fontSize: 14.sp,
          onPressed: () => Navigator.pushNamed(context, Routes.kycVerificationScreen),
        )
      else
        const SupplierKycReadOnlyNote(),
      if (previous.isNotEmpty) ...[
        UIHelper.verticalSpace(24.h),
        SupplierKycSection(
          title: 'kyc_previous_rounds'.tr,
          child: SupplierKycHistoryList(entries: previous),
        ),
      ],
    ];
  }
}
