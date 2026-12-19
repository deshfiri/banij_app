import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../common_widget/hero_page_header.dart';
import '../../../../../helpers/ui_helpers.dart';
import '../../../../../providers/supplier_register_provider.dart';
import '../../../../shared/auth/presentation/widgets/auth_bottom_navigation_bar.dart';
import '../../../../shared/auth/presentation/widgets/auth_components.dart';
import '../../../../shared/auth/presentation/widgets/auth_scaffold.dart';
import '../../../../shared/auth/presentation/widgets/auth_section_card.dart';
import 'widgets/supplier_business_fields.dart';
import 'widgets/supplier_contact_fields.dart';
import 'widgets/supplier_register_step.dart';
import 'widgets/supplier_security_fields.dart';

/// Three-step supplier registration (business → contact & documents →
/// security) in the dashboard pattern: the standard header with a step
/// pill, a step-progress card, the current step's section card and the
/// back / continue bar. State lives in [SupplierRegisterProvider].
class SupplierRegisterScreen extends StatefulWidget {
  const SupplierRegisterScreen({super.key});

  @override
  State<SupplierRegisterScreen> createState() => _SupplierRegisterScreenState();
}

class _SupplierRegisterScreenState extends State<SupplierRegisterScreen> {
  late final SupplierRegisterProvider _formProvider;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Looked up once here: providers cannot be read from a disposed context.
    _formProvider = context.read<SupplierRegisterProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _formProvider.resetSupplierForm());
  }

  @override
  void dispose() {
    // Reset after this frame: notifying listeners while the tree is being
    // torn down would throw.
    final provider = _formProvider;
    WidgetsBinding.instance.addPostFrameCallback((_) => provider.resetSupplierForm());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SupplierRegisterProvider>();
    final current = provider.currentStep;
    final step = SupplierRegisterStep.of(current);
    final total = SupplierRegisterStep.all.length;

    return AuthScaffold(
      title: 'become_a_supplier'.tr,
      subtitle: 'supplier_subtitle'.tr,
      badge: HeroCountPill(label: '$current/$total'),
      onBack: () => provider.handleBack(context),
      bottomNavigationBar: AuthBottomNavigationBar(
        continueLabel: current == total ? 'create_supplier_account'.tr : 'continue'.tr,
        isLoading: provider.isLoading,
        onBack: () => provider.handleBack(context),
        onContinue: () => provider.handleContinue(context, _formKey),
      ),
      body: AuthScrollBody(
        children: [
          AuthSectionCard(
            child: AuthStepIndicator(
              titles: ['step_business'.tr, 'step_contact'.tr, 'step_security'.tr],
              currentStep: current,
            ),
          ),
          UIHelper.verticalSpace(14.h),
          Form(
            key: _formKey,
            child: AuthSectionCard(
              icon: step.icon,
              title: step.titleKey.tr,
              subtitle: step.subtitleKey.tr,
              child: switch (current) {
                1 => SupplierBusinessFields(provider: provider),
                2 => SupplierContactFields(provider: provider),
                _ => SupplierSecurityFields(provider: provider),
              },
            ),
          ),
          UIHelper.verticalSpace(20.h),
          AuthLinkPrompt(
            prompt: 'already_supplier'.tr,
            actionLabel: 'sign_in'.tr,
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
