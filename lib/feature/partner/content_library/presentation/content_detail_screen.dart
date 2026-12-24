import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../common_widget/empty_state_widget.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/toast.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../customers/presentation/widgets/customer_placeholder.dart';
import '../data/content_library_rx.dart';
import '../model/content_detail_model.dart';

/// Content Detail Screen matching the reference screenshot design A-to-Z:
/// Fetches `GET /content-library/{slug}` and displays product info, release items, and block links.
class ContentDetailScreen extends StatefulWidget {
  final String slug;

  const ContentDetailScreen({super.key, required this.slug});

  static Future<void> open(BuildContext context, {required String slug}) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ContentDetailScreen(slug: slug)),
    );
  }

  @override
  State<ContentDetailScreen> createState() => _ContentDetailScreenState();
}

class _ContentDetailScreenState extends State<ContentDetailScreen> {
  bool _isLoading = true;
  String? _error;
  ContentDetailData? _detailData;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final res = await contentLibraryRxObj.fetchContentDetail(widget.slug);
      if (mounted) {
        setState(() {
          _detailData = res.data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openUrl(String urlString) async {
    final uri = Uri.tryParse(urlString.trim());
    if (uri == null) {
      ToastUtil.showErrorMessage('Could not open link'.tr);
      return;
    }
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (_) {
      ToastUtil.showErrorMessage('Could not open link'.tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = _detailData?.product;
    final releases = _detailData?.releases ?? [];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: product?.name ?? 'Content Details'.tr,
              subtitle: product != null ? '${product.category} · SKU: ${product.sku}' : '',
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: primaryOrange))
                  : _error != null
                      ? CustomerPlaceholder(
                          icon: Icons.error_outline_rounded,
                          title: 'Could not load content'.tr,
                          message: _error!,
                          actionLabel: 'Retry'.tr,
                          onAction: _fetchDetail,
                        )
                      : RefreshIndicator(
                          color: primaryOrange,
                          onRefresh: _fetchDetail,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 40.h),
                            children: [
                              // Product Header Card
                              if (product != null)
                                Container(
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: AppColorsTheme.cardBg(context),
                                    borderRadius: BorderRadius.circular(16.r),
                                    border: Border.all(color: AppColorsTheme.borderColor(context)),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 64.w,
                                        height: 64.w,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(12.r),
                                          color: AppColorsTheme.innerCardBg(context),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(12.r),
                                          child: product.image?.url != null
                                              ? Image.network(product.image!.url!, fit: BoxFit.cover)
                                              : Icon(Icons.perm_media_rounded, color: primaryOrange, size: 28.sp),
                                        ),
                                      ),
                                      UIHelper.horizontalSpace(12.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              product.name,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w900,
                                                color: AppColorsTheme.textMainColor(context),
                                              ),
                                            ),
                                            UIHelper.verticalSpace(4.h),
                                            Text(
                                              product.sku,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w800,
                                                color: primaryOrange,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              UIHelper.verticalSpace(16.h),
                              // Releases list
                              if (releases.isEmpty)
                                EmptyStateWidget(
                                  icon: Icons.perm_media_outlined,
                                  message: 'No releases found'.tr,
                                  subtitle: 'Marketing assets will appear here when published.'.tr,
                                )
                              else
                                for (int rIndex = 0; rIndex < releases.length; rIndex++) ...[
                                  if (rIndex > 0) UIHelper.verticalSpace(16.h),
                                  _ReleaseSection(
                                    release: releases[rIndex],
                                    index: rIndex,
                                    isLatest: rIndex == 0,
                                    onOpenUrl: _openUrl,
                                  ),
                                ],
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReleaseSection extends StatelessWidget {
  final ContentReleaseItem release;
  final int index;
  final bool isLatest;
  final ValueChanged<String> onOpenUrl;

  const _ReleaseSection({
    required this.release,
    required this.index,
    required this.isLatest,
    required this.onOpenUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Release Header
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 10.h),
            child: Row(
              children: [
                Text(
                  'Release ${index < 9 ? '0${index + 1}' : '${index + 1}'}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                if (isLatest) ...[
                  UIHelper.horizontalSpace(8.w),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: successGreen.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 6.w, height: 6.w, decoration: const BoxDecoration(color: successGreen, shape: BoxShape.circle)),
                        UIHelper.horizontalSpace(4.w),
                        Text(
                          'Latest'.tr,
                          style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w800, color: successGreen),
                        ),
                      ],
                    ),
                  ),
                ],
                const Spacer(),
                Text(
                  release.publishedAt,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ],
            ),
          ),
          Divider(color: AppColorsTheme.borderColor(context), height: 1.h),
          // Blocks
          if (release.blocks.isEmpty)
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Text('No files in this release'.tr, style: TextStyle(fontSize: 12.sp, color: AppColorsTheme.textMutedColor(context))),
            )
          else
            for (int b = 0; b < release.blocks.length; b++) ...[
              if (b > 0) Divider(color: AppColorsTheme.borderColor(context), height: 1.h),
              _BlockTile(block: release.blocks[b], onOpenUrl: onOpenUrl),
            ],
        ],
      ),
    );
  }
}

class _BlockTile extends StatelessWidget {
  final ContentBlockItem block;
  final ValueChanged<String> onOpenUrl;

  const _BlockTile({required this.block, required this.onOpenUrl});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: primaryOrange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              block.type == 'video' ? Icons.play_circle_fill_rounded : Icons.insert_drive_file_rounded,
              color: primaryOrange,
              size: 20.sp,
            ),
          ),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  block.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                UIHelper.verticalSpace(2.h),
                Text(
                  block.url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    color: AppColorsTheme.textMutedColor(context),
                  ),
                ),
              ],
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          // Preview Button
          ElevatedButton.icon(
            onPressed: () => onOpenUrl(block.url),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryOrange,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
              elevation: 0,
            ),
            icon: Icon(Icons.play_arrow_rounded, size: 14.sp),
            label: Text('Preview'.tr, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w800)),
          ),
          UIHelper.horizontalSpace(6.w),
          // Open Link Button
          OutlinedButton.icon(
            onPressed: () => onOpenUrl(block.url),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryOrange,
              side: BorderSide(color: primaryOrange.withValues(alpha: 0.4)),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
            ),
            icon: Icon(Icons.open_in_new_rounded, size: 13.sp),
            label: Text('Open link'.tr, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
