import 'dart:developer';

import '../model/my_product_model.dart';
import '../model/order_model.dart';
import 'order_api.dart';

/// Finds the invoice for a product the account owns: the invoice of the
/// newest wholesale order that bought it.
///
/// `/my-products` has no order or invoice reference, so this reads the
/// wholesale orders (`GET /wholesale/orders`, newest first) and matches their
/// lines to the product by SKU (the product's or any variant's), else by
/// name. When the list rows carry no lines, the orders' details are read a
/// few at a time, stopping at the first match.
class ProductInvoiceLookup {
  final Future<List<OrderItemModel>> Function() _listOrders;
  final Future<OrderItemModel> Function(String orderId) _orderDetail;

  /// Order details read at once while searching.
  final int batchSize;

  ProductInvoiceLookup({
    Future<List<OrderItemModel>> Function()? listOrders,
    Future<OrderItemModel> Function(String orderId)? orderDetail,
    this.batchSize = 4,
  })  : _listOrders = listOrders ?? _defaultList,
        _orderDetail = orderDetail ?? OrderApi.instance.getOrderDetail;

  static Future<List<OrderItemModel>> _defaultList() async =>
      (await OrderApi.instance.getOrders('/wholesale/orders')).data ?? const [];

  /// The newest order's invoice for [product], or null when none of the
  /// recent orders bought it or no invoice is issued yet.
  Future<OrderInvoiceModel?> latestInvoiceFor(ProductItemModel product) async {
    final skus = productSkus(product);
    final name = product.name?.trim().toLowerCase();
    final orders = await _listOrders();

    for (var start = 0; start < orders.length; start += batchSize) {
      final batch = orders.skip(start).take(batchSize).toList();
      // Use the row when it already has lines; read the detail otherwise.
      final detailed = await Future.wait(batch.map((order) async {
        if (order.lines?.isNotEmpty == true && order.invoice != null) return order;
        final id = order.id?.toString();
        if (id == null || id.isEmpty) return order;
        try {
          return await _orderDetail(id);
        } catch (error) {
          log('Order $id detail failed: $error');
          return order;
        }
      }));
      // Newest first: the first match in list order wins.
      for (final order in detailed) {
        final invoiceId = order.invoice?.id?.trim();
        if (invoiceId != null && invoiceId.isNotEmpty && orderHasProduct(order, skus: skus, name: name)) {
          return order.invoice;
        }
      }
    }
    return null;
  }

  /// The product's SKU and every variant SKU, lower-cased.
  static Set<String> productSkus(ProductItemModel product) => {
        product.sku,
        ...?product.ownershipDetails?.units.map((u) => u.sku),
      }.whereType<String>().map((s) => s.trim().toLowerCase()).where((s) => s.isNotEmpty).toSet();

  /// Whether one of [order]'s lines is the product: same SKU, or (when the
  /// line has no SKU) the same name.
  static bool orderHasProduct(OrderItemModel order, {required Set<String> skus, String? name}) {
    for (final line in order.lines ?? const <OrderLineModel>[]) {
      final sku = line.sku?.trim().toLowerCase();
      if (sku != null && sku.isNotEmpty) {
        if (skus.contains(sku)) return true;
        continue;
      }
      final lineName = line.name?.trim().toLowerCase();
      if (name != null && name.isNotEmpty && lineName == name) return true;
    }
    return false;
  }
}
