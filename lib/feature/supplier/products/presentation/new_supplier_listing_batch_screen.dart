import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/error_message.dart';
import '../../../../helpers/toast.dart';
import 'controllers/new_supplier_listing_batch_controller.dart';
import 'widgets/new_supplier_listing_batch/supplier_new_batch_form.dart';

/// New listing batch: a title field and Start batch, which creates the
/// batch and closes with true. Pass a [controller] to drive it from outside
/// (tests); otherwise it creates one.
class NewSupplierListingBatchScreen extends StatelessWidget {
  final NewSupplierListingBatchController? controller;

  const NewSupplierListingBatchScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider.value(
        value: controller,
        child: const _NewBatchView(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => NewSupplierListingBatchController(),
      child: const _NewBatchView(),
    );
  }
}

/// The page: the header and the new batch card below it.
class _NewBatchView extends StatelessWidget {
  const _NewBatchView();

  @override
  Widget build(BuildContext context) {
    final titleController = context
        .select<NewSupplierListingBatchController, TextEditingController>(
          (c) => c.titleController,
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'supplier_batch_form_title'.tr,
              subtitle: 'supplier_batch_form_subtitle'.tr,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
                  child: SupplierNewBatchForm(
                    titleController: titleController,
                    onStart: () => _NewBatchActions.start(context),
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

/// What Start batch does: creates the batch through the controller, says
/// how it went and, once created, closes with true.
abstract final class _NewBatchActions {
  static Future<void> start(BuildContext context) async {
    final controller = context.read<NewSupplierListingBatchController>();
    try {
      await controller.create();
      if (!context.mounted) return;
      ToastUtil.showSuccessMessage('Listing batch created'.tr);
      Navigator.pop(context, true);
    } catch (error) {
      if (!context.mounted) return;
      ToastUtil.showErrorMessage(error.apiErrorMessage);
    }
  }
}
