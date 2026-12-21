import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../../constants/color.dart';
import '../../../../../../helpers/error_message.dart';
import '../../../../../../helpers/toast.dart';
import '../../../../../../helpers/ui_helpers.dart';
import '../../../../finance/model/invoice_list_model.dart';
import '../../../../finance/presentation/invoice_details_screen.dart';
import '../../../../finance/presentation/invoices_receipts_screen.dart';
import '../../../data/product_invoice_lookup.dart';
import '../../../model/my_product_model.dart';
import '../../../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import 'product_detail_widgets.dart';

/// Read-only details of a product this account has bought (My Products):
/// what was bought and at what price, the stock it holds, the prices it may
/// resell at and where it is on sale. No ordering here.
class MyProductOwnershipCard extends StatelessWidget {
  final ProductItemModel product;

  const MyProductOwnershipCard({super.key, required this.product});

  /// Units × the current wholesale price, in the price's currency. Null
  /// when either is unknown. Only an estimate: the price may have changed
  /// since the purchase (the invoices hold the exact amounts paid).
  static String? approxPurchaseValue(ProductItemModel product) {
    final units = product.ownedUnits;
    final price = product.wholesale?.price;
    final unitPrice = double.tryParse((price?.amount ?? '').replaceAll(RegExp(r'[^0-9.]'), ''));
    if (units == null || units <= 0 || unitPrice == null) return null;
    final currency = (price?.currency ?? 'BDT').trim();
    final symbol = const {'BDT': '৳', 'USD': '\$', 'EUR': '€', 'GBP': '£'}[currency] ?? '$currency ';
    return '$symbol${NumberFormat('#,##0.00', 'en_US').format(units * unitPrice)}';
  }

  @override
  Widget build(BuildContext context) {
    final ownership = product.ownershipDetails;
    final totals = ownership?.totals;
    final units = ownership?.units ?? const <ProductOwnershipUnitModel>[];
    final storefronts = ownership?.storefronts ?? const <Map<String, dynamic>>[];
    final partner = product.partnerSelling;
    final sellingPrices = <(String, PriceModel?)>[
      ('Suggested selling price', partner?.suggestedSellingPrice),
      ('Minimum selling price', partner?.minimumSellingPrice),
      ('Maximum selling price', partner?.maximumSellingPrice),
    ].where((e) => _price(e.$2) != null).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _purchase(context),
        if (totals != null) ...[
          UIHelper.verticalSpace(14.h),
          _stock(context, totals, units),
        ],
        if (sellingPrices.isNotEmpty || storefronts.isNotEmpty) ...[
          UIHelper.verticalSpace(14.h),
          _selling(context, sellingPrices, storefronts),
        ],
        UIHelper.verticalSpace(14.h),
        _ViewInvoiceButton(product: product),
      ],
    );
  }

  Widget _purchase(BuildContext context) {
    final units = product.ownedUnits;
    final unitPrice = _price(product.wholesale?.price);
    final value = approxPurchaseValue(product);
    final muted = AppColorsTheme.textMutedColor(context);

    return ProductSectionCard(
      accentColor: AccentStripCard.accentAt(2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(context, Icons.shopping_bag_outlined, 'Your purchase'.tr),
          UIHelper.verticalSpace(14.h),
          Row(
            children: [
              Expanded(child: _figure(context, 'Units purchased'.tr, units?.toString() ?? '—')),
              Expanded(child: _figure(context, 'Wholesale price (per unit)'.tr, unitPrice ?? '—')),
            ],
          ),
          if (value != null) ...[
            UIHelper.verticalSpace(14.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: primaryOrange.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: primaryOrange.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Approx. purchase value'.tr, style: TextStyle(fontSize: 11.5.sp, color: muted, fontWeight: FontWeight.w600)),
                  UIHelper.verticalSpace(2.h),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w900, color: primaryOrange),
                    ),
                  ),
                  UIHelper.verticalSpace(4.h),
                  Text(
                    'Units × today\'s wholesale price. Your invoices show the exact amount paid.'.tr,
                    style: TextStyle(fontSize: 11.sp, height: 1.35, color: muted),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stock(BuildContext context, ProductOwnershipTotalsModel totals, List<ProductOwnershipUnitModel> units) {
    final tiles = <(String, int?, Color)>[
      ('Available', totals.available, successGreen),
      ('Reserved', totals.reserved, warningYellow),
      ('Sold', totals.sold, infoBlue),
      ('Unavailable', totals.unavailable, AppColorsTheme.textMutedColor(context)),
    ];
    // Per variant only when there is more than one to tell apart.
    final variants = units.length > 1 ? units : const <ProductOwnershipUnitModel>[];

    return ProductSectionCard(
      accentColor: AccentStripCard.neutralOf(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(context, Icons.inventory_2_outlined, 'Your stock'.tr),
          UIHelper.verticalSpace(12.h),
          Row(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) UIHelper.horizontalSpace(8.w),
                Expanded(child: _stockTile(context, tiles[i].$1.tr, tiles[i].$2, tiles[i].$3)),
              ],
            ],
          ),
          if (variants.isNotEmpty) ...[
            UIHelper.verticalSpace(14.h),
            Divider(height: 1, color: AppColorsTheme.borderColor(context)),
            for (final unit in variants)
              Padding(
                padding: EdgeInsets.only(top: 10.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _variantLabel(unit),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorsTheme.textMainColor(context),
                        ),
                      ),
                    ),
                    UIHelper.horizontalSpace(8.w),
                    Text(
                      '${'Bought'.tr} ${unit.purchased ?? 0}  ·  ${'Available'.tr} ${unit.available ?? 0}',
                      style: TextStyle(fontSize: 11.sp, color: AppColorsTheme.textMutedColor(context)),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _selling(BuildContext context, List<(String, PriceModel?)> prices, List<Map<String, dynamic>> storefronts) {
    final names = storefronts
        .map((s) => (s['name'] ?? s['title'] ?? s['domain'] ?? s['url'])?.toString())
        .whereType<String>()
        .where((n) => n.trim().isNotEmpty)
        .toList();

    return ProductSectionCard(
      accentColor: AccentStripCard.accentAt(1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(context, Icons.sell_outlined, 'Reselling'.tr),
          for (final (label, price) in prices) ...[
            UIHelper.verticalSpace(10.h),
            Row(
              children: [
                Expanded(
                  child: Text(label.tr, style: TextStyle(fontSize: 12.5.sp, color: AppColorsTheme.textMutedColor(context))),
                ),
                Text(
                  _price(price)!,
                  style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800, color: AppColorsTheme.textMainColor(context)),
                ),
              ],
            ),
          ],
          if (storefronts.isNotEmpty) ...[
            UIHelper.verticalSpace(12.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.storefront_outlined, size: 16.sp, color: successGreen),
                UIHelper.horizontalSpace(8.w),
                Expanded(
                  child: Text(
                    names.isEmpty
                        ? 'On sale in @count of your storefronts'.trParams({'count': '${storefronts.length}'})
                        : '${'On sale at'.tr} ${names.join(', ')}',
                    style: TextStyle(fontSize: 12.sp, height: 1.35, color: AppColorsTheme.textMainColor(context)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _title(BuildContext context, IconData icon, String text) => ProductCardTitle(icon: icon, title: text);

  Widget _figure(BuildContext context, String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 2,
            style: TextStyle(fontSize: 11.5.sp, color: AppColorsTheme.textMutedColor(context), fontWeight: FontWeight.w600),
          ),
          UIHelper.verticalSpace(3.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900, color: AppColorsTheme.textMainColor(context)),
            ),
          ),
        ],
      );

  Widget _stockTile(BuildContext context, String label, int? value, Color color) => Container(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 4.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: color.withValues(alpha: 0.22)),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value?.toString() ?? '—',
                style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w900, color: color),
              ),
            ),
            UIHelper.verticalSpace(2.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w600, color: AppColorsTheme.textMutedColor(context)),
              ),
            ),
          ],
        ),
      );

  /// "L · Red" from a variant map, the variant text, else the SKU.
  static String _variantLabel(ProductOwnershipUnitModel unit) {
    final variant = unit.variant;
    if (variant is Map) {
      final named = variant['name'] ?? variant['label'];
      if (named != null) return named.toString();
      final parts = variant.values.where((v) => v != null && v.toString().isNotEmpty).map((v) => v.toString());
      if (parts.isNotEmpty) return parts.join(' · ');
    }
    if (variant is String && variant.trim().isNotEmpty) return variant;
    return unit.sku ?? 'Variant'.tr;
  }

  static String? _price(PriceModel? price) {
    final formatted = price?.formatted?.trim();
    if (formatted != null && formatted.isNotEmpty) return formatted;
    final amount = price?.amount?.trim();
    if (amount == null || amount.isEmpty) return null;
    final currency = price?.currency?.trim();
    return currency == null || currency.isEmpty || currency == 'BDT' ? '৳$amount' : '$currency $amount';
  }
}

/// "View invoice": finds the invoice of the newest order that bought the
/// product and opens Invoice Details with its id. When none is found (no
/// invoice issued yet, or an older order), says so and shows all invoices.
class _ViewInvoiceButton extends StatefulWidget {
  final ProductItemModel product;

  const _ViewInvoiceButton({required this.product});

  @override
  State<_ViewInvoiceButton> createState() => _ViewInvoiceButtonState();
}

class _ViewInvoiceButtonState extends State<_ViewInvoiceButton> {
  bool _finding = false;

  Future<void> _open() async {
    if (_finding) return;
    setState(() => _finding = true);
    try {
      final invoice = await ProductInvoiceLookup().latestInvoiceFor(widget.product);
      if (!mounted) return;
      if (invoice != null) {
        await InvoiceDetailsScreen.open(context, invoice: InvoiceItemModel(id: invoice.id, number: invoice.number));
      } else {
        ToastUtil.showInfoMessage('No invoice found for this product yet. Showing all invoices.'.tr);
        await InvoicesReceiptsScreen.open(context, initialTab: 'Invoices');
      }
    } catch (e) {
      final message = e.apiErrorMessage;
      ToastUtil.showErrorMessage(message.isNotEmpty ? message : 'Could not load the invoice. Please try again.'.tr);
    } finally {
      if (mounted) setState(() => _finding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        onPressed: _finding ? null : _open,
        icon: _finding
            ? SizedBox.square(
                dimension: 16.sp,
                child: const CircularProgressIndicator(strokeWidth: 2, color: primaryOrange),
              )
            : Icon(Icons.receipt_long_rounded, size: 18.sp),
        label: Text(
          (_finding ? 'Finding invoice…' : 'View invoice').tr,
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryOrange,
          disabledForegroundColor: primaryOrange.withValues(alpha: 0.7),
          side: BorderSide(color: primaryOrange.withValues(alpha: 0.6)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
        ),
      ),
    );
  }
}
