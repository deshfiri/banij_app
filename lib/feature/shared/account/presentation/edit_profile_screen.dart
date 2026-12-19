import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/form/form_bottom_bar.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../networks/api_access.dart';
import '../../../../providers/account_provider.dart';
import '../../../supplier/account/presentation/controllers/supplier_edit_profile_controller.dart';
import '../../../supplier/account/presentation/widgets/supplier_profile_form.dart';
import '../../dashboard/model/current_user_model.dart';
import 'controllers/edit_profile_controller.dart';
import 'controllers/partner_edit_profile_controller.dart';
import 'widgets/edit_profile/discard_changes_dialog.dart';
import 'widgets/edit_profile/edit_profile_load_error.dart';
import 'widgets/edit_profile/edit_profile_photo_card.dart';
import 'widgets/edit_profile/partner_profile_form.dart';

/// Account › Edit profile: the photo, then the details the person may
/// change (partner: name and email; supplier: contact person, business
/// address and language) and Save. Leaving with unsaved changes asks
/// first. Pass a [controller] to drive it from outside (tests).
class EditProfileScreen extends StatelessWidget {
  final bool isSupplier;
  final EditProfileController? controller;

  const EditProfileScreen({super.key, this.isSupplier = false, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider<EditProfileController>.value(value: controller, child: const _EditProfileView());
    }
    return ChangeNotifierProvider<EditProfileController>(
      create: (context) => isSupplier
          ? (SupplierEditProfileController()..load())
          : PartnerEditProfileController(account: context.read<AccountProvider>(), user: _currentUser()),
      child: const _EditProfileView(),
    );
  }

  /// The signed-in person already loaded from `/auth/me`, if any.
  static CurrentUserData? _currentUser() {
    final stream = currentUserRxObj.getCurrentUserData;
    final value = stream.hasValue ? stream.value : null;
    return value is CurrentUserModel ? value.data : null;
  }
}

/// The page: header, photo card and the role's fields, with the save bar.
class _EditProfileView extends StatelessWidget {
  const _EditProfileView();

  Future<void> _save(BuildContext context, EditProfileController controller) async {
    FocusScope.of(context).unfocus();
    final saved = await controller.save();
    if (saved && context.mounted) Navigator.pop(context);
  }

  Future<void> _confirmLeave(BuildContext context) async {
    if (await DiscardChangesDialog.confirm(context) && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<EditProfileController>();
    final showForm = !controller.isLoading && controller.loadError == null;

    return PopScope(
      canPop: !controller.hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave(context);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColorsTheme.pageBackground(context),
          body: Column(
            children: [
              HeroPageHeader(title: 'prof_edit_profile'.tr, subtitle: 'Keep your photo and details up to date.'),
              Expanded(
                child: controller.isLoading
                    ? const Center(child: CircularProgressIndicator(color: primaryOrange))
                    : controller.loadError != null
                    ? EditProfileLoadError(message: controller.loadError!, onRetry: controller.retry)
                    : const _EditProfileBody(),
              ),
            ],
          ),
          bottomNavigationBar: showForm
              ? FormBottomBar(
                  label: 'Save changes',
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: controller.isSaving,
                  onPressed: controller.hasChanges ? () => _save(context, controller) : null,
                )
              : null,
        ),
      ),
    );
  }
}

/// Scrollable form: the photo card, then the fields for the role.
class _EditProfileBody extends StatelessWidget {
  const _EditProfileBody();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<EditProfileController>();
    final fields = switch (controller) {
      SupplierEditProfileController supplier => SupplierProfileForm(controller: supplier),
      PartnerEditProfileController partner => PartnerProfileForm(controller: partner),
      _ => const SizedBox.shrink(),
    };

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 24.h),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                EditProfilePhotoCard(name: controller.displayName, subtitle: controller.displaySubtitle),
                UIHelper.verticalSpace(14.h),
                fields,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
