import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_kyc_model.dart';

/// Card with a title row (and optional [trailing] text on its right), a
/// divider and its [child] below ("Reviewer feedback", "Documents").
class SupplierKycSection extends StatelessWidget {
  final String title;

  /// Short muted text beside the title (e.g. "Submitted 2 Dec 2026").
  final String? trailing;
  final Widget child;

  const SupplierKycSection({super.key, required this.title, this.trailing, required this.child});

  @override
  Widget build(BuildContext context) {
    final border = AppColorsTheme.borderColor(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: border, width: 1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColorsTheme.textMainColor(context),
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  UIHelper.horizontalSpace(8.w),
                  Text(
                    trailing!,
                    style: TextStyle(fontSize: 11.5.sp, color: AppColorsTheme.textMutedColor(context)),
                  ),
                ],
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: border),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// The reviewer's message as plain text.
class SupplierKycFeedbackText extends StatelessWidget {
  final String feedback;

  const SupplierKycFeedbackText({super.key, required this.feedback});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Text(
        feedback,
        style: TextStyle(fontSize: 13.sp, height: 1.45, color: AppColorsTheme.textMainColor(context)),
      ),
    );
  }
}

/// Every supplied document, one row each with dividers between, or a note
/// when there are none.
class SupplierKycDocumentList extends StatelessWidget {
  final List<SupplierKycDocument> documents;

  const SupplierKycDocumentList({super.key, required this.documents});

  @override
  Widget build(BuildContext context) {
    if (documents.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Text(
          'kyc_no_documents'.tr,
          style: TextStyle(fontSize: 12.5.sp, color: AppColorsTheme.textMutedColor(context)),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < documents.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: AppColorsTheme.borderColor(context)),
          _DocumentRow(document: documents[i]),
        ],
      ],
    );
  }
}

/// File icon, what the document is, and its file name · size.
class _DocumentRow extends StatelessWidget {
  final SupplierKycDocument document;

  const _DocumentRow({required this.document});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final details = document.details;
    final title = document.label.isNotEmpty ? document.label : document.originalName;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 11.h),
      child: Row(
        children: [
          Icon(Icons.description_outlined, size: 20.sp, color: muted),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                if (details.isNotEmpty && details != title) ...[
                  UIHelper.verticalSpace(2.h),
                  Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.sp, color: muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lock icon and "This submission is being reviewed and is read-only."
class SupplierKycReadOnlyNote extends StatelessWidget {
  const SupplierKycReadOnlyNote({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);

    return Row(
      children: [
        Icon(Icons.lock_outline_rounded, size: 17.sp, color: muted),
        UIHelper.horizontalSpace(8.w),
        Expanded(
          child: Text(
            'kyc_read_only_note'.tr,
            style: TextStyle(fontSize: 12.5.sp, height: 1.35, color: muted),
          ),
        ),
      ],
    );
  }
}

/// Placeholder in the screen's layout while the first load runs.
class SupplierKycSkeleton extends StatelessWidget {
  const SupplierKycSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget block(double height) => Container(
          height: height,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
        );

    return Shimmer.fromColors(
      baseColor: AppColorsTheme.shimmerBase(context),
      highlightColor: AppColorsTheme.shimmerHighlight(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [block(112.h), UIHelper.verticalSpace(16.h), block(220.h)],
      ),
    );
  }
}
