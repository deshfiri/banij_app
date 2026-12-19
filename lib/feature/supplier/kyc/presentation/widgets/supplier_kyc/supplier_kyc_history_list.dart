import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_kyc_model.dart';
import '../../../../core/presentation/widgets/supplier_status_pill.dart';
import 'supplier_kyc_ui.dart';

/// Earlier rounds, one row each with dividers between: the decision as a
/// coloured pill, when it was submitted and reviewed, and the reviewer's
/// message for it.
class SupplierKycHistoryList extends StatelessWidget {
  final List<SupplierKycHistoryEntry> entries;

  const SupplierKycHistoryList({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: AppColorsTheme.borderColor(context)),
          _HistoryRow(entry: entries[i]),
        ],
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final SupplierKycHistoryEntry entry;

  const _HistoryRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final submitted = entry.submittedAt;
    final reviewed = entry.reviewedAt;
    final note = entry.decisionNote;
    final dates = [
      if (submitted != null) 'kyc_submitted_on'.trParams({'date': SupplierKycUi.date(submitted)}),
      if (reviewed != null) 'kyc_reviewed_on'.trParams({'date': SupplierKycUi.date(reviewed)}),
    ].join(' · ');
    final label = entry.statusLabel.isNotEmpty ? entry.statusLabel : entry.status.replaceAll('_', ' ').capitalizeFirst ?? '';

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 11.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty)
            Row(children: [Flexible(child: SupplierStatusPill(label: label, tone: SupplierKycUi.tone(entry.status)))]),
          if (dates.isNotEmpty) ...[
            UIHelper.verticalSpace(6.h),
            Text(dates, style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context))),
          ],
          if (note != null) ...[
            UIHelper.verticalSpace(6.h),
            Text(
              note,
              style: TextStyle(fontSize: 12.5.sp, height: 1.4, color: AppColorsTheme.textMainColor(context)),
            ),
          ],
        ],
      ),
    );
  }
}
