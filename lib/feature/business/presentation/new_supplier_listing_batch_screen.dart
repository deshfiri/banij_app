import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/toast.dart';
import '../../../helpers/ui_helpers.dart';

class NewSupplierListingBatchScreen extends StatefulWidget {
  const NewSupplierListingBatchScreen({super.key});

  @override
  State<NewSupplierListingBatchScreen> createState() =>
      _NewSupplierListingBatchScreenState();
}

class _NewSupplierListingBatchScreenState
    extends State<NewSupplierListingBatchScreen> {
  final TextEditingController _titleController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _startBatch() async {
    final title = _titleController.text.trim();
    final now = DateTime.now();
    final date =
        '${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}/${now.year}';
    final reference =
        'SLL-${now.year}-${now.millisecondsSinceEpoch.toString().substring(7)}';

    final storage = GetStorage();
    final existing =
        storage.read<List>('supplier_listing_batches') ?? const <dynamic>[];
    final rows = existing
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    rows.insert(0, {
      'reference': reference,
      'title': title.isEmpty ? 'Untitled batch' : title,
      'products': 0,
      'status': 'Draft',
      'updated_at': date,
    });
    await storage.write('supplier_listing_batches', rows);
    if (!mounted) return;
    ToastUtil.showSuccessMessage('Listing batch created');
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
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
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppColorsTheme.cardBg(context),
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: AppColorsTheme.borderColor(context),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primaryOrange.withValues(alpha: 0.04),
                          blurRadius: 10.r,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'supplier_batch_title_field'.tr,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorsTheme.textMainColor(context),
                          ),
                        ),
                        UIHelper.verticalSpace(6.h),
                        TextField(
                          controller: _titleController,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            color: AppColorsTheme.textMainColor(context),
                          ),
                          decoration: _inputDecoration(context),
                        ),
                        UIHelper.verticalSpace(16.h),
                        SizedBox(
                          height: 48.h,
                          child: ElevatedButton(
                            onPressed: _startBatch,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryOrange,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            child: Text(
                              'supplier_batch_start'.tr,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      hintText: 'supplier_batch_title_hint'.tr,
      hintStyle: TextStyle(
        fontSize: 12.sp,
        color: AppColorsTheme.textMutedColor(context),
      ),
      filled: true,
      fillColor: AppColorsTheme.background(context),
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
      enabledBorder: border(AppColorsTheme.borderColor(context)),
      focusedBorder: border(primaryOrange, 1.5),
    );
  }
}
