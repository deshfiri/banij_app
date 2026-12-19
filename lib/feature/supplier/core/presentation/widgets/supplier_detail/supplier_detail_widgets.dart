import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../../../common_widget/empty_state_widget.dart';
import '../../../../../../common_widget/hero_page_header.dart';
import '../../../../../../common_widget/tone_badge_widget.dart';
import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/supplier_status_change_model.dart';
import '../../controllers/supplier_detail_controller.dart';

/// "5 Dec 2026, 2:00 PM" in local time; empty when [raw] is empty or not a
/// date.
String supplierDetailDate(String raw) {
  final date = DateTime.tryParse(raw);
  return date == null ? '' : DateFormat('d MMM yyyy, h:mm a').format(date.toLocal());
}

/// A raw status made readable: "under_review" → "Under review".
String supplierReadableStatus(String raw) {
  if (raw.isEmpty) return '';
  final words = raw.replaceAll('_', ' ');
  return words[0].toUpperCase() + words.substring(1);
}

/// Loads one record and shows it under the standard header: a placeholder
/// while loading, an error with retry, or [builder]'s sections in a
/// pull-to-refresh list. [load] is the data call (an Rx method; tests pass
/// a fake). Pass a [controller] to drive it from outside; otherwise it
/// creates one from [load] and loads on open.
class SupplierDetailPage<T> extends StatelessWidget {
  final Future<T> Function() load;
  final String Function(T? record) title;
  final String Function(T? record) subtitle;
  final List<Widget> Function(BuildContext context, T record) builder;

  /// Shown when the record could not be loaded.
  final String errorMessage;
  final SupplierDetailController<T>? controller;

  const SupplierDetailPage({
    super.key,
    required this.load,
    required this.title,
    required this.subtitle,
    required this.builder,
    required this.errorMessage,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final view = _SupplierDetailView<T>(title: title, subtitle: subtitle, builder: builder, errorMessage: errorMessage);
    final controller = this.controller;
    if (controller != null) {
      return ChangeNotifierProvider<SupplierDetailController<T>>.value(value: controller, child: view);
    }
    return ChangeNotifierProvider<SupplierDetailController<T>>(
      create: (_) => SupplierDetailController<T>(load)..refresh(),
      child: view,
    );
  }
}

class _SupplierDetailView<T> extends StatelessWidget {
  final String Function(T? record) title;
  final String Function(T? record) subtitle;
  final List<Widget> Function(BuildContext context, T record) builder;
  final String errorMessage;

  const _SupplierDetailView({
    required this.title,
    required this.subtitle,
    required this.builder,
    required this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplierDetailController<T>>();
    final record = controller.record;
    final List<Widget> children;
    if (record != null) {
      children = builder(context, record);
    } else if (controller.isLoading || controller.error == null) {
      children = const [_DetailPlaceholder()];
    } else {
      final error = controller.error!;
      children = [
        SizedBox(
          height: 260.h,
          child: EmptyStateWidget(
            icon: Icons.error_outline_rounded,
            message: errorMessage,
            subtitle: error.isEmpty ? null : error,
          ),
        ),
        Center(
          child: TextButton.icon(
            onPressed: controller.refresh,
            style: TextButton.styleFrom(foregroundColor: primaryOrange),
            icon: const Icon(Icons.refresh_rounded),
            label: Text('Retry'.tr),
          ),
        ),
      ];
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(title: title(record), subtitle: subtitle(record)),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                backgroundColor: AppColorsTheme.cardBg(context),
                onRefresh: () => controller.refresh(showLoader: false),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
                  children: children,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Brand-gradient card at the top of a detail page: [label] over a large
/// [value], a status pill and an optional [caption] line.
class SupplierDetailSummary extends StatelessWidget {
  final String label;
  final String value;
  final String statusLabel;

  /// API tone (success, warning, info, danger, neutral) for the pill text.
  final String statusTone;
  final String caption;

  const SupplierDetailSummary({
    super.key,
    required this.label,
    required this.value,
    this.statusLabel = '',
    this.statusTone = '',
    this.caption = '',
  });

  @override
  Widget build(BuildContext context) {
    final (toneColor, _) = ToneBadge.styleFor(statusTone);
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColorsTheme.homeHeroGradient(context),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(color: primaryOrange.withValues(alpha: 0.16), blurRadius: 14.r, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.82)),
                ),
              ),
              if (statusLabel.isNotEmpty)
                Flexible(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.r)),
                    child: Text(
                      statusLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w800, color: toneColor),
                    ),
                  ),
                ),
            ],
          ),
          UIHelper.verticalSpace(6.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value.isEmpty ? '—' : value,
              maxLines: 1,
              style: TextStyle(fontSize: 27.sp, fontWeight: FontWeight.w900, color: Colors.white),
            ),
          ),
          if (caption.isNotEmpty) ...[
            UIHelper.verticalSpace(5.h),
            Text(caption, style: TextStyle(fontSize: 11.sp, color: Colors.white.withValues(alpha: 0.82))),
          ],
        ],
      ),
    );
  }
}

/// A label / value pair in a [SupplierDetailSection]; skipped when the
/// value is empty.
class SupplierDetailRow {
  final String label;
  final String value;
  final bool emphasize;

  const SupplierDetailRow(this.label, this.value, {this.emphasize = false});
}

/// Bordered card with an icon and title, then label / value [rows] (empty
/// ones skipped) and/or a [child].
class SupplierDetailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<SupplierDetailRow> rows;
  final Widget? child;

  const SupplierDetailSection({super.key, required this.title, required this.icon, this.rows = const [], this.child});

  @override
  Widget build(BuildContext context) {
    final visible = rows.where((row) => row.value.isNotEmpty).toList();
    final child = this.child;
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18.sp, color: primaryOrange),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w900, color: AppColorsTheme.textMainColor(context)),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          for (var i = 0; i < visible.length; i++) ...[
            if (i > 0) UIHelper.verticalSpace(10.h),
            _InfoRow(row: visible[i]),
          ],
          if (child != null) ...[
            if (visible.isNotEmpty) UIHelper.verticalSpace(12.h),
            child,
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final SupplierDetailRow row;

  const _InfoRow({required this.row});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(row.label, style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context))),
        ),
        UIHelper.horizontalSpace(12.w),
        Flexible(
          child: Text(
            row.value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w800,
              color: row.emphasize ? primaryOrange : AppColorsTheme.textMainColor(context),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tinted line with an icon: a failure reason or a note.
class SupplierDetailNote extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const SupplierDetailNote({super.key, required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16.sp, color: color),
          UIHelper.horizontalSpace(8.w),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 12.sp, height: 1.35, fontWeight: FontWeight.w600, color: color)),
          ),
        ],
      ),
    );
  }
}

/// The status history as a dotted timeline: "Requested → Under review",
/// the reason, then the time and who made the change. The latest step is
/// highlighted.
class SupplierStatusTimeline extends StatelessWidget {
  final List<SupplierStatusChange> history;

  /// A status value in the app's language.
  final String Function(String status) labelFor;

  const SupplierStatusTimeline({super.key, required this.history, required this.labelFor});

  static const _changedByKeys = {
    'supplier': 'supplier_changed_by_supplier',
    'staff': 'supplier_changed_by_staff',
    'system': 'supplier_changed_by_system',
    'scheduled check': 'supplier_changed_by_scheduled',
  };

  String _changedBy(String raw) {
    final key = _changedByKeys[raw.toLowerCase()];
    return key == null ? raw : key.tr;
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Column(
      children: [
        for (var i = 0; i < history.length; i++)
          Builder(builder: (context) {
            final change = history[i];
            final isLast = i == history.length - 1;
            final steps = [change.previousStatus, change.newStatus]
                .where((status) => status.isNotEmpty)
                .map(labelFor)
                .toList();
            final meta = [supplierDetailDate(change.changedAt), if (change.changedBy.isNotEmpty) _changedBy(change.changedBy)]
                .where((part) => part.isNotEmpty)
                .join(' · ');
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 3.h),
                    child: Icon(Icons.circle, size: 9.sp, color: isLast ? primaryOrange : infoBlue),
                  ),
                  UIHelper.horizontalSpace(10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // "From → To", the arrow an icon so it shows in any font.
                        Text.rich(
                          TextSpan(
                            children: [
                              if (steps.isEmpty) const TextSpan(text: '—'),
                              for (var s = 0; s < steps.length; s++) ...[
                                if (s > 0)
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                                      child: Icon(Icons.arrow_forward_rounded, size: 12.sp, color: muted),
                                    ),
                                  ),
                                TextSpan(text: steps[s]),
                              ],
                            ],
                          ),
                          style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
                        ),
                        if (change.reason.isNotEmpty) ...[
                          UIHelper.verticalSpace(3.h),
                          Text(change.reason, style: TextStyle(fontSize: 10.sp, color: muted)),
                        ],
                        if (meta.isNotEmpty) ...[
                          UIHelper.verticalSpace(3.h),
                          Text(meta, style: TextStyle(fontSize: 9.5.sp, color: muted)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _DetailPlaceholder extends StatelessWidget {
  const _DetailPlaceholder();

  @override
  Widget build(BuildContext context) {
    Widget block(double height) => Container(
          height: height,
          margin: EdgeInsets.only(bottom: 14.h),
          decoration: BoxDecoration(color: AppColorsTheme.shimmerBase(context), borderRadius: BorderRadius.circular(18.r)),
        );
    return Column(children: [block(120.h), block(170.h), block(150.h)]);
  }
}
