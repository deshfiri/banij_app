import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../supplier/address/presentation/controllers/supplier_address_form_controller.dart';
import '../model/address_model.dart';
import 'controllers/address_form_controller.dart';
import '../../../../common_widget/form/form_bottom_bar.dart';
import 'widgets/add_address/address_contact_section.dart';
import 'widgets/add_address/address_details_section.dart';
import 'widgets/add_address/address_location_section.dart';
import 'widgets/add_address/address_type_section.dart';
import 'widgets/addresses/address_content_frame.dart';

/// Add a new address, or edit [address]. [isSupplier] offers the
/// supplier's address types and saves through `/supplier/addresses`. Pass a
/// [controller] to drive it from outside (tests); otherwise it creates one
/// and loads the locations on open.
class AddAddressScreen extends StatelessWidget {
  final AddressItemModel? address;
  final bool isSupplier;
  final AddressFormController? controller;

  const AddAddressScreen({
    super.key,
    this.address,
    this.isSupplier = false,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: _AddAddressView(isSupplier: isSupplier),
      );
    }
    return ChangeNotifierProvider<AddressFormController>(
      create: (_) => (isSupplier
          ? SupplierAddressFormController(address: address)
          : AddressFormController(address: address))
        ..loadLocations(),
      child: _AddAddressView(isSupplier: isSupplier),
    );
  }
}

/// The page: the header, the form sections (a spinner while the locations
/// load) and the save bar.
class _AddAddressView extends StatelessWidget {
  final bool isSupplier;

  const _AddAddressView({required this.isSupplier});

  /// Saves; closes the screen when it worked.
  Future<void> _submit(BuildContext context, AddressFormController controller) async {
    final saved = await controller.submit();
    if (saved && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AddressFormController>();
    final isEdit = controller.isEdit;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: isEdit ? 'Edit Address'.tr : 'Add New Address'.tr,
              subtitle: isEdit
                  ? 'Update the contact and location details.'
                  : isSupplier
                      ? 'Add a registered, pickup or return address.'
                      : 'Add a business, operational or shipping address.',
            ),
            Expanded(
              child: controller.isLoadingLocations
                  ? const Center(child: CircularProgressIndicator(color: primaryOrange))
                  : GestureDetector(
                      onTap: () => FocusScope.of(context).unfocus(),
                      child: SingleChildScrollView(
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 24.h),
                        child: AddressContentFrame(
                          child: Column(
                            children: [
                              const AddressTypeSection(),
                              UIHelper.verticalSpace(14.h),
                              const AddressContactSection(),
                              UIHelper.verticalSpace(14.h),
                              const AddressLocationSection(),
                              UIHelper.verticalSpace(14.h),
                              const AddressDetailsSection(),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
        bottomNavigationBar: controller.isLoadingLocations
            ? null
            : FormBottomBar(
                label: isEdit ? 'Update Address' : 'Save Address',
                icon: Icons.check_circle_outline_rounded,
                isLoading: controller.isLoading,
                onPressed: () => _submit(context, controller),
              ),
      ),
    );
  }
}
