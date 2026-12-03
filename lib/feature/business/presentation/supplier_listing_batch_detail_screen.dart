import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../common_widget/hero_page_header.dart';
import '../../../constants/app_constants.dart';
import '../../../constants/color.dart';
import '../../../helpers/di.dart';
import '../../../helpers/toast.dart';
import '../../../helpers/ui_helpers.dart';
import '../data/supplier_listing_batch_api.dart';
import '../model/supplier_listing_batch_model.dart';

class SupplierListingBatchDetailScreen extends StatefulWidget {
  final SupplierListingBatchModel batch;

  const SupplierListingBatchDetailScreen({super.key, required this.batch});

  @override
  State<SupplierListingBatchDetailScreen> createState() =>
      _SupplierListingBatchDetailScreenState();
}

class _SupplierListingBatchDetailScreenState
    extends State<SupplierListingBatchDetailScreen> {
  late SupplierListingBatchModel _batch;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _batch = widget.batch;
    _fetch();
  }

  Future<void> _fetch({bool showLoader = true}) async {
    if (showLoader) setState(() => _isLoading = true);
    try {
      final lot = _batch.id.isNotEmpty ? _batch.id : _batch.reference;
      final batch = await SupplierListingBatchApi.instance.fetchBatch(lot);
      if (!mounted) return;
      setState(() {
        _batch = batch;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  bool get _isDraft => _batch.status.toLowerCase().contains('draft');

  Future<void> _submit() async {
    final lot = _batch.id.isNotEmpty ? _batch.id : _batch.reference;
    try {
      await SupplierListingBatchApi.instance.submitBatch(lot);
      if (!mounted) return;
      ToastUtil.showSuccessMessage('Batch submitted for review');
      await _fetch(showLoader: false);
    } catch (error) {
      if (!mounted) return;
      ToastUtil.showErrorMessage(
        error.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(context, _batch);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.background(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: _batch.title,
              subtitle: _batch.reference,
              badge: Container(
                padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: statusColor.withValues(alpha: 0.40),
                  ),
                ),
                child: Text(
                  _batch.statusLabel.isEmpty
                      ? _batch.status
                      : _batch.statusLabel,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                onRefresh: () => _fetch(showLoader: false),
                child: _isLoading
                    ? const _BatchDetailShimmer()
                    : _isDraft
                    ? _DraftBatchBody(batch: _batch)
                    : _ReviewBatchBody(batch: _batch, onSubmit: _submit),
              ),
            ),
          ],
        ),
        bottomNavigationBar: !_isLoading && _isDraft && _batch.items.isNotEmpty
            ? _SubmitBatchBar(onSubmit: _submit)
            : null,
      ),
    );
  }

  Color _statusColor(
    BuildContext context,
    SupplierListingBatchModel batch,
  ) {
    switch (batch.statusTone.toLowerCase()) {
      case 'success':
        return successGreen;
      case 'info':
        return infoBlue;
      case 'warning':
        return warningYellow;
      case 'danger':
      case 'error':
        return errorRed;
    }

    final key = batch.status.toLowerCase();
    if (key.contains('review')) return infoBlue;
    if (key.contains('approved') || key.contains('active')) {
      return successGreen;
    }
    if (key.contains('reject') || key.contains('failed')) {
      return errorRed;
    }
    return AppColorsTheme.textMutedColor(context);
  }
}

class _DraftBatchBody extends StatelessWidget {
  final SupplierListingBatchModel batch;

  const _DraftBatchBody({required this.batch});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 28.h),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                batch.title,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColorsTheme.textMainColor(context),
                ),
              ),
              UIHelper.verticalSpace(8.h),
              Text(
                'Add every product you want reviewed together, then submit them all at once. Nothing is sent to our team until you submit the whole batch.',
                style: TextStyle(
                  fontSize: 12.5.sp,
                  height: 1.45,
                  color: AppColorsTheme.textMutedColor(context),
                ),
              ),
              UIHelper.verticalSpace(18.h),
              Wrap(
                spacing: 10.w,
                runSpacing: 8.h,
                children: [
                  _ActionButton(
                    icon: Icons.add_rounded,
                    label: 'Add a product',
                    onTap: () {
                      ToastUtil.showSuccessMessage(
                        'Product selection is ready for API integration',
                      );
                    },
                  ),
                  _ActionButton(
                    icon: Icons.delete_outline_rounded,
                    label: 'Discard empty batch',
                    outlined: true,
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
              UIHelper.verticalSpace(20.h),
              if (batch.items.isNotEmpty)
                for (final item in batch.items) _BatchItemCard(item: item),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewBatchBody extends StatelessWidget {
  final SupplierListingBatchModel batch;
  final VoidCallback onSubmit;

  const _ReviewBatchBody({required this.batch, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 28.h),
      children: [for (final item in batch.items) _BatchItemCard(item: item)],
    );
  }
}

class _BatchItemCard extends StatelessWidget {
  final SupplierListingBatchItem item;

  const _BatchItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = item.status.toLowerCase().contains('review')
        ? infoBlue
        : item.status.toLowerCase().contains('approved')
        ? successGreen
        : warningYellow;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isDark
              ? darkCardBorderColor
              : primaryOrange.withValues(alpha: 0.20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                    if (item.reference.isNotEmpty)
                      Text(
                        item.reference,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColorsTheme.textMutedColor(context),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  item.statusLabel.isEmpty ? 'Pending' : item.statusLabel,
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(10.h),
          for (final variant in item.variants) ...[
            Text(
              variant.label.isEmpty ? item.name : variant.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: AppColorsTheme.textMainColor(context),
              ),
            ),
            UIHelper.verticalSpace(3.h),
            Text(
              'Your rate (BDT): ${variant.rate.isEmpty ? '—' : variant.rate}  •  '
              'Available quantity: ${variant.quantity.isEmpty ? '—' : variant.quantity}',
              style: TextStyle(
                fontSize: 11.5.sp,
                color: AppColorsTheme.textMutedColor(context),
              ),
            ),
            UIHelper.verticalSpace(6.h),
          ],
          if (item.imageUrl != null && item.imageUrl!.isNotEmpty) ...[
            UIHelper.verticalSpace(12.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: CachedNetworkImage(
                imageUrl: item.imageUrl!,
                width: 140.w,
                height: 100.h,
                fit: BoxFit.cover,
                httpHeaders: () {
                  final token = appData.read(kKeyAccessToken)?.toString() ?? '';
                  return token.isEmpty
                      ? const <String, String>{}
                      : <String, String>{
                          'Authorization': 'Bearer $token',
                          'Accept': 'application/json',
                        };
                }(),
                placeholder: (_, _) => Container(
                  width: 140.w,
                  height: 100.h,
                  color: AppColorsTheme.innerCardBg(context),
                  child: Center(
                    child: SizedBox(
                      width: 18.w,
                      height: 18.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primaryOrange,
                      ),
                    ),
                  ),
                ),
                errorWidget: (_, _, _) => Container(
                  width: 140.w,
                  height: 100.h,
                  color: AppColorsTheme.innerCardBg(context),
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool outlined;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      foregroundColor: outlined
          ? AppColorsTheme.textMainColor(context)
          : primaryOrange,
      minimumSize: Size(0, 44.h),
      side: BorderSide(
        color: outlined
            ? AppColorsTheme.borderColor(context)
            : primaryOrange.withValues(alpha: 0.55),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
    );
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18.sp),
      label: Text(
        label,
        style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w800),
      ),
      style: style,
    );
  }
}

class _SubmitBatchBar extends StatelessWidget {
  final VoidCallback onSubmit;

  const _SubmitBatchBar({required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 12.h),
        child: SizedBox(
          height: 48.h,
          child: ElevatedButton(
            onPressed: onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryOrange,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: Text(
              'Submit batch for review',
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
    );
  }
}

class _BatchDetailShimmer extends StatelessWidget {
  const _BatchDetailShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(20.w),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        Container(
          height: 180.h,
          decoration: BoxDecoration(
            color: AppColorsTheme.innerCardBg(context),
            borderRadius: BorderRadius.circular(18.r),
          ),
        ),
      ],
    );
  }
}
