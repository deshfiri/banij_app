import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/circular_add_button.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../supplier/address/presentation/controllers/supplier_addresses_controller.dart';
import '../model/address_model.dart';
import 'controllers/addresses_controller.dart';
import 'widgets/addresses/address_card.dart';
import 'widgets/addresses/address_content_frame.dart';
import 'widgets/addresses/address_count_header.dart';
import 'widgets/addresses/address_empty_state.dart';
import 'widgets/addresses/address_list_shimmer.dart';
import 'widgets/addresses/responsive_card_grid.dart';

/// Business tools › Addresses: the account's saved addresses (default one
/// highlighted) with Edit, and Add address. [isSupplier] loads the
/// supplier's addresses (`/supplier/addresses`) instead of the partner's.
/// Pass a [controller] to drive it from outside (tests); otherwise it
/// creates one and loads on open.
class AddressesScreen extends StatelessWidget {
  final bool isSupplier;
  final AddressesController? controller;

  const AddressesScreen({super.key, this.isSupplier = false, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: _AddressesView(isSupplier: isSupplier),
      );
    }
    return ChangeNotifierProvider<AddressesController>(
      create: (_) => (isSupplier ? SupplierAddressesController() : AddressesController())..refresh(),
      child: _AddressesView(isSupplier: isSupplier),
    );
  }
}

/// Opens the add / edit form ([address] to edit one), then reloads the
/// list quietly when it closes.
void _openAddressForm(BuildContext context, [AddressItemModel? address]) {
  final controller = context.read<AddressesController>();
  Navigator.pushNamed(
    context,
    Routes.addAddressScreen,
    arguments: address,
  ).then((_) {
    if (context.mounted) controller.refresh(showLoader: false);
  });
}

/// The page: the header, the addresses and the add button.
class _AddressesView extends StatelessWidget {
  final bool isSupplier;

  const _AddressesView({required this.isSupplier});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'Addresses',
              subtitle: isSupplier
                  ? 'Your registered, pickup and return addresses.'
                  : 'Your business, operational and shipping addresses.',
            ),
            Expanded(child: _AddressesContent(isSupplier: isSupplier)),
          ],
        ),
        floatingActionButton: CircularAddButton(
          tooltip: 'add_address'.tr,
          onPressed: () => _openAddressForm(context),
        ),
      ),
    );
  }
}

/// Placeholders while loading, then the saved addresses (or the empty
/// state), with pull to refresh.
class _AddressesContent extends StatelessWidget {
  final bool isSupplier;

  const _AddressesContent({required this.isSupplier});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AddressesController>();
    final addresses = controller.addresses;

    if (controller.isLoading) return const AddressListShimmer();

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: () => controller.refresh(showLoader: false),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, CircularAddButton.scrollClearance),
        child: AddressContentFrame(
          maxWidth: 1000,
          child: addresses.isEmpty
              ? AddressEmptyState(
                  message: isSupplier
                      ? 'Add your registered, pickup or return address so pickups and returns go to the right place.'
                      : AddressEmptyState.partnerMessage,
                  onAdd: () => _openAddressForm(context),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AddressCountHeader(count: addresses.length),
                    UIHelper.verticalSpace(12.h),
                    ResponsiveCardGrid(
                      children: [
                        for (final item in addresses)
                          AddressCard(
                            name: item.contactName ?? item.recipientName,
                            type: item.type ?? 'business',
                            phone: item.contactMobile ?? item.phone,
                            fullAddress: item.fullAddressFormatted,
                            isDefault: item.isDefault == true,
                            onEdit: () => _openAddressForm(context, item),
                          ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
