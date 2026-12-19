import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/website_settings_models.dart';
import '../partner_ui.dart';

/// The Brand section's content: a live preview of the storefront's top
/// (banner, logo, name, tagline and colours, from the form as typed) in a
/// small browser frame, then a row each for the logo and the banner with
/// Upload/Change and Remove.
class SettingsBrandPanel extends StatelessWidget {
  final WebsiteSettings settings;
  final WebsiteImageLimits limits;
  final String name;
  final String tagline;
  final String primaryColor;
  final String secondaryColor;
  final bool Function(WebsiteImageAsset asset) isBusy;
  final ValueChanged<WebsiteImageAsset> onUpload;
  final ValueChanged<WebsiteImageAsset> onRemove;

  const SettingsBrandPanel({
    super.key,
    required this.settings,
    required this.limits,
    required this.name,
    required this.tagline,
    required this.primaryColor,
    required this.secondaryColor,
    required this.isBusy,
    required this.onUpload,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final border = AppColorsTheme.borderColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The preview, framed like a small browser window.
        Container(
          decoration: BoxDecoration(
            color: AppColorsTheme.cardBg(context),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BrowserBar(host: settings.host),
              _Preview(
                bannerUrl: settings.bannerUrl,
                logoUrl: settings.logoUrl,
                name: name.trim().isEmpty ? settings.name : name.trim(),
                tagline: tagline.trim(),
                primary: WebsiteColors.toColor(primaryColor),
                secondary: WebsiteColors.toColor(secondaryColor),
              ),
            ],
          ),
        ),
        UIHelper.verticalSpace(12.h),
        Container(
          decoration: BoxDecoration(
            color: AppColorsTheme.innerCardBg(context),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: border),
          ),
          child: Column(
            children: [
              for (final asset in WebsiteImageAsset.values) ...[
                if (asset != WebsiteImageAsset.values.first) Divider(height: 1, color: border),
                _AssetRow(
                  asset: asset,
                  url: settings.imageUrl(asset),
                  busy: isBusy(asset),
                  onUpload: () => onUpload(asset),
                  onRemove: () => onRemove(asset),
                ),
              ],
            ],
          ),
        ),
        UIHelper.verticalSpace(10.h),
        Row(
          children: [
            Icon(Icons.info_outline_rounded, size: 14.sp, color: AppColorsTheme.textMutedColor(context)),
            UIHelper.horizontalSpace(6.w),
            Expanded(
              child: Text(
                '@types, up to @size.'.trParams({'types': limits.typesLabel, 'size': limits.sizeLabel}),
                style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Three dots and the shop's address, so the preview reads as the website.
class _BrowserBar extends StatelessWidget {
  final String host;

  const _BrowserBar({required this.host});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      color: AppColorsTheme.innerCardBg(context),
      child: Row(
        children: [
          for (final c in const [Color(0xFFEF4444), Color(0xFFF59E0B), Color(0xFF22C55E)]) ...[
            Container(width: 7.w, height: 7.w, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
            UIHelper.horizontalSpace(4.w),
          ],
          UIHelper.horizontalSpace(6.w),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: AppColorsTheme.cardBg(context),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock_rounded, size: 10.sp, color: muted),
                  UIHelper.horizontalSpace(4.w),
                  Expanded(
                    child: Text(
                      host.isEmpty ? '—' : host,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w600, color: muted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  final String? bannerUrl;
  final String? logoUrl;
  final String name;
  final String tagline;
  final Color primary;
  final Color secondary;

  const _Preview({
    required this.bannerUrl,
    required this.logoUrl,
    required this.name,
    required this.tagline,
    required this.primary,
    required this.secondary,
  });

  @override
  Widget build(BuildContext context) {
    final logoSize = 64.w;
    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [primary, secondary]),
      ),
      child: Center(
        child: Icon(Icons.panorama_rounded, size: 30.sp, color: WebsiteColors.onColor(primary).withValues(alpha: 0.45)),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            AspectRatio(
              aspectRatio: 3,
              child: bannerUrl == null
                  ? placeholder
                  : CachedNetworkImage(
                      imageUrl: bannerUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => placeholder,
                      errorWidget: (_, _, _) => placeholder,
                    ),
            ),
            Positioned(
              top: 10.h,
              right: 10.w,
              child: _PreviewTag(label: 'Preview'.tr),
            ),
            Positioned(
              left: 16.w,
              bottom: -logoSize / 2,
              child: Container(
                width: logoSize,
                height: logoSize,
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: AppColorsTheme.cardBg(context),
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(color: AppColorsTheme.borderColor(context)),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 10.r, offset: const Offset(0, 3))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15.r),
                  child: _LogoImage(url: logoUrl, name: name, color: primary),
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, logoSize / 2 + 10.h, 16.w, 14.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w900, color: AppColorsTheme.textMainColor(context)),
                    ),
                    UIHelper.verticalSpace(2.h),
                    Text(
                      tagline.isEmpty ? 'Add a tagline to tell customers what you sell.'.tr : tagline,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        height: 1.3,
                        fontStyle: tagline.isEmpty ? FontStyle.italic : FontStyle.normal,
                        color: AppColorsTheme.textMutedColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              UIHelper.horizontalSpace(10.w),
              _ColourDots(primary: primary, secondary: secondary),
            ],
          ),
        ),
      ],
    );
  }
}

class _LogoImage extends StatelessWidget {
  final String? url;
  final String name;
  final Color color;

  const _LogoImage({required this.url, required this.name, required this.color});

  @override
  Widget build(BuildContext context) {
    final initial = Container(
      color: color,
      alignment: Alignment.center,
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.w900, color: WebsiteColors.onColor(color)),
      ),
    );
    if (url == null) return initial;
    return CachedNetworkImage(
      imageUrl: url!,
      fit: BoxFit.cover,
      placeholder: (_, _) => initial,
      errorWidget: (_, _, _) => initial,
    );
  }
}

class _PreviewTag extends StatelessWidget {
  final String label;

  const _PreviewTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.visibility_rounded, size: 11.sp, color: Colors.white),
          UIHelper.horizontalSpace(4.w),
          Text(label, style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w700, color: Colors.white)),
        ],
      ),
    );
  }
}

/// The two brand colours, overlapping.
class _ColourDots extends StatelessWidget {
  final Color primary;
  final Color secondary;

  const _ColourDots({required this.primary, required this.secondary});

  @override
  Widget build(BuildContext context) {
    final size = 22.w;
    final ring = Border.all(color: AppColorsTheme.textMutedColor(context).withValues(alpha: 0.35), width: 1.5);
    return SizedBox(
      width: size * 1.7,
      height: size,
      child: Stack(
        children: [
          Positioned(
            right: 0,
            child: Container(width: size, height: size, decoration: BoxDecoration(color: secondary, shape: BoxShape.circle, border: ring)),
          ),
          Container(width: size, height: size, decoration: BoxDecoration(color: primary, shape: BoxShape.circle, border: ring)),
        ],
      ),
    );
  }
}

class _AssetRow extends StatelessWidget {
  final WebsiteImageAsset asset;
  final String? url;
  final bool busy;
  final VoidCallback onUpload;
  final VoidCallback onRemove;

  const _AssetRow({
    required this.asset,
    required this.url,
    required this.busy,
    required this.onUpload,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isLogo = asset == WebsiteImageAsset.logo;
    final hasImage = url != null;
    final muted = AppColorsTheme.textMutedColor(context);

    final thumb = Container(
      width: isLogo ? 44.w : 66.w,
      height: 44.w,
      decoration: BoxDecoration(
        color: AppColorsTheme.innerCardBg(context),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColorsTheme.borderColor(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasImage
          ? CachedNetworkImage(
              imageUrl: url!,
              fit: BoxFit.cover,
              errorWidget: (_, _, _) => Icon(Icons.broken_image_outlined, size: 18.sp, color: muted),
            )
          : Icon(isLogo ? Icons.storefront_rounded : Icons.panorama_rounded, size: 18.sp, color: muted),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 4.w, 12.h),
      child: Row(
        children: [
          thumb,
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (isLogo ? 'Logo' : 'Banner').tr,
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
                ),
                UIHelper.verticalSpace(2.h),
                Text(
                  hasImage
                      ? 'Uploaded'.tr
                      : (isLogo ? 'A square image works best.' : 'A wide image (about 3:1) works best.').tr,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5.sp, color: hasImage ? successGreen : muted),
                ),
              ],
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          PartnerActionButton(
            label: (hasImage ? 'Change' : 'Upload').tr,
            icon: Icons.file_upload_outlined,
            busy: busy,
            onPressed: onUpload,
          ),
          if (hasImage)
            IconButton(
              tooltip: (isLogo ? 'Remove logo' : 'Remove banner').tr,
              onPressed: busy ? null : onRemove,
              icon: Icon(Icons.delete_outline_rounded, size: 20.sp, color: errorRed),
            )
          else
            UIHelper.horizontalSpace(8.w),
        ],
      ),
    );
  }
}
