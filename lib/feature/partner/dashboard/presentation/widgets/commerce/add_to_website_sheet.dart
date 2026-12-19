import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/toast.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../model/my_product_model.dart';
import '../../controllers/my_product_websites_controller.dart';
import '../../website_screen.dart';
import '../website/website_card.dart';
import 'product_detail_widgets.dart';

/// My Products details: "Sell on your website" with the Add to my website
/// button.
class SellOnWebsiteCard extends StatelessWidget {
  final VoidCallback onAdd;

  const SellOnWebsiteCard({super.key, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return ProductSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.storefront_outlined, size: 18.sp, color: primaryOrange),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: Text(
                  'Sell on your website'.tr,
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(6.h),
          Text(
            'Put this product on sale on one of your websites, at your own price.'.tr,
            style: TextStyle(fontSize: 12.5.sp, height: 1.4, color: AppColorsTheme.textMutedColor(context)),
          ),
          UIHelper.verticalSpace(12.h),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onAdd,
              icon: Icon(Icons.add_business_outlined, size: 18.sp),
              label: Text('Add to my website'.tr, style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800)),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryOrange,
                side: BorderSide(color: primaryOrange.withValues(alpha: 0.6)),
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet: the account's websites, with Add / Take off for this
/// product and an optional selling price checked by the server.
class AddToWebsiteSheet extends StatefulWidget {
  final MyProductWebsitesController controller;

  /// After a website was changed (the screen reloads My Products).
  final VoidCallback? onChanged;

  const AddToWebsiteSheet({super.key, required this.controller, this.onChanged});

  static Future<void> show(
    BuildContext context, {
    required ProductItemModel product,
    VoidCallback? onChanged,
    MyProductWebsitesController? controller,
  }) {
    final c = controller ?? MyProductWebsitesController(product);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddToWebsiteSheet(controller: c, onChanged: onChanged),
    ).whenComplete(() {
      if (controller == null) c.dispose();
    });
  }

  @override
  State<AddToWebsiteSheet> createState() => _AddToWebsiteSheetState();
}

class _AddToWebsiteSheetState extends State<AddToWebsiteSheet> {
  final TextEditingController _price = TextEditingController();
  String? _priceError;

  MyProductWebsitesController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    if (_c.websites.isEmpty && !_c.isLoading) _c.load();
  }

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  Future<void> _add(WebsiteListItem website) async {
    final priceError = MyProductWebsitesController.validatePrice(_price.text);
    setState(() => _priceError = priceError?.tr);
    if (priceError != null) return;
    FocusScope.of(context).unfocus();
    final error = await _c.putOnSale(website, price: _price.text);
    if (error != null) {
      ToastUtil.showErrorMessage(error.tr);
      return;
    }
    ToastUtil.showSuccessMessage('Now on sale on @website'.trParams({'website': website.name}));
    widget.onChanged?.call();
  }

  Future<void> _takeOff(WebsiteListItem website) async {
    final error = await _c.takeOffSale(website);
    if (error != null) {
      ToastUtil.showErrorMessage(error.tr);
      return;
    }
    ToastUtil.showSuccessMessage('Taken off @website'.trParams({'website': website.name}));
    widget.onChanged?.call();
  }

  /// No website yet: close the sheet and open My websites (New website).
  void _requestWebsite() {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(MaterialPageRoute(builder: (_) => const WebsiteScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.88),
        child: Container(
          decoration: BoxDecoration(
            color: AppColorsTheme.cardBg(context),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: SafeArea(
            top: false,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      margin: EdgeInsets.only(top: 10.h, bottom: 6.h),
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: AppColorsTheme.borderColor(context),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  _header(context),
                  _priceField(context),
                  Divider(height: 1, color: AppColorsTheme.borderColor(context)),
                  Flexible(child: _body(context)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 6.h, 8.w, 4.h),
      child: Row(
        children: [
          Icon(Icons.add_business_outlined, size: 20.sp, color: primaryOrange),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add to my website'.tr,
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w900, color: AppColorsTheme.textMainColor(context)),
                ),
                if (_c.product.name?.trim().isNotEmpty == true)
                  Text(
                    _c.product.name!.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.sp, color: AppColorsTheme.textMutedColor(context)),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Close'.tr,
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.close_rounded, color: AppColorsTheme.textMutedColor(context)),
          ),
        ],
      ),
    );
  }

  Widget _priceField(BuildContext context) {
    final partner = _c.product.partnerSelling;
    String? shown(PriceModel? p) => p?.formatted ?? p?.amount;
    final min = shown(partner?.minimumSellingPrice);
    final max = shown(partner?.maximumSellingPrice);
    final suggested = shown(partner?.suggestedSellingPrice);
    final muted = AppColorsTheme.textMutedColor(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your selling price (optional)'.tr,
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: AppColorsTheme.textMainColor(context)),
          ),
          UIHelper.verticalSpace(8.h),
          TextField(
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            onChanged: (_) {
              if (_priceError != null) setState(() => _priceError = null);
            },
            style: TextStyle(fontSize: 14.sp, color: AppColorsTheme.textMainColor(context)),
            decoration: InputDecoration(
              prefixText: '৳ ',
              hintText: suggested == null ? 'e.g. 1250.00' : 'Suggested: @price'.trParams({'price': suggested}),
              hintStyle: TextStyle(fontSize: 13.sp, color: muted),
              errorText: _priceError,
              isDense: true,
              filled: true,
              fillColor: AppColorsTheme.background(context),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: AppColorsTheme.borderColor(context)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: AppColorsTheme.borderColor(context)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: primaryOrange),
              ),
            ),
          ),
          if (min != null && max != null) ...[
            UIHelper.verticalSpace(6.h),
            Text(
              'Allowed: @min – @max'.trParams({'min': min, 'max': max}),
              style: TextStyle(fontSize: 11.5.sp, color: muted),
            ),
          ],
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (_c.isLoading) {
      return Padding(
        padding: EdgeInsets.all(32.w),
        child: const Center(child: CircularProgressIndicator(color: primaryOrange)),
      );
    }
    if (_c.error != null) {
      return _Message(
        icon: Icons.cloud_off_rounded,
        text: _c.error!.tr,
        action: TextButton(onPressed: _c.load, child: Text('retry'.tr)),
      );
    }
    if (_c.websites.isEmpty) {
      return _Message(
        icon: Icons.language_rounded,
        text: 'You have no website yet.'.tr,
        action: ElevatedButton(
          onPressed: _requestWebsite,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryOrange,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
          ),
          child: Text('Request a website'.tr, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
      itemCount: _c.websites.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: AppColorsTheme.borderColor(context)),
      itemBuilder: (context, index) {
        final website = _c.websites[index];
        return _WebsiteRow(
          website: website,
          onSale: _c.isOnSale(website),
          busy: _c.isBusy(website.id!),
          price: _c.priceOn(website.id!),
          onAdd: () => _add(website),
          onTakeOff: () => _takeOff(website),
        );
      },
    );
  }
}

/// One website: name and address, then Add, On sale (with Take off), or
/// Awaiting approval.
class _WebsiteRow extends StatelessWidget {
  final WebsiteListItem website;
  final bool onSale;
  final bool busy;
  final String? price;
  final VoidCallback onAdd;
  final VoidCallback onTakeOff;

  const _WebsiteRow({
    required this.website,
    required this.onSale,
    required this.busy,
    required this.price,
    required this.onAdd,
    required this.onTakeOff,
  });

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: primaryOrange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(Icons.language_rounded, size: 18.sp, color: primaryOrange),
          ),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  website.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
                ),
                Text(
                  website.host,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5.sp, color: muted),
                ),
                if (onSale && price != null)
                  Text(
                    '${'Selling at'.tr} $price',
                    style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w700, color: successGreen),
                  ),
              ],
            ),
          ),
          UIHelper.horizontalSpace(8.w),
          _action(context),
        ],
      ),
    );
  }

  Widget _action(BuildContext context) {
    if (busy) {
      return SizedBox.square(
        dimension: 22.w,
        child: const CircularProgressIndicator(strokeWidth: 2.2, color: primaryOrange),
      );
    }
    if (website.awaitingApproval && !onSale) {
      return _Chip(icon: Icons.lock_clock_rounded, label: 'Awaiting approval'.tr, color: AppColorsTheme.textMutedColor(context));
    }
    if (onSale) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Chip(icon: Icons.check_circle_rounded, label: 'On sale'.tr, color: successGreen),
          TextButton(
            onPressed: onTakeOff,
            style: TextButton.styleFrom(
              foregroundColor: errorRed,
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              minimumSize: Size(0, 30.h),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text('Take off'.tr, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w800)),
          ),
        ],
      );
    }
    return ElevatedButton.icon(
      onPressed: onAdd,
      icon: Icon(Icons.add_rounded, size: 16.sp),
      label: Text('Add'.tr, style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w800)),
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryOrange,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Chip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.sp, color: color),
          UIHelper.horizontalSpace(4.w),
          Text(label, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}

/// Centered icon, message and one action (loading failed, no websites).
class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget action;

  const _Message({required this.icon, required this.text, required this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 38.sp, color: AppColorsTheme.textMutedColor(context)),
          UIHelper.verticalSpace(10.h),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.sp, height: 1.4, color: AppColorsTheme.textMutedColor(context)),
          ),
          UIHelper.verticalSpace(12.h),
          action,
        ],
      ),
    );
  }
}
