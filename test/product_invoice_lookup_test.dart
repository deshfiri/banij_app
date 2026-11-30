import 'package:bbnij/feature/dashboard/data/product_invoice_lookup.dart';
import 'package:bbnij/feature/dashboard/model/my_product_model.dart';
import 'package:bbnij/feature/dashboard/model/order_model.dart';
import 'package:flutter_test/flutter_test.dart';

OrderItemModel order(String id, {List<Map<String, dynamic>>? lines, String? invoiceId}) => OrderItemModel.fromJson({
      'id': id,
      'lines': ?lines,
      if (invoiceId != null) 'invoice': {'id': invoiceId, 'number': 'INV-$invoiceId'},
    });

final rice = ProductItemModel.fromJson({
  'name': 'Premium Basmati Rice 25kg',
  'sku': 'RICE-25',
  'ownership': {
    'units': [
      {'sku': 'RICE-25-A'},
      {'sku': 'RICE-25-B'},
    ],
  },
});

void main() {
  test('product SKUs include every variant, case-insensitive', () {
    expect(ProductInvoiceLookup.productSkus(rice), {'rice-25', 'rice-25-a', 'rice-25-b'});
  });

  test('rows with lines: newest matching order wins, no detail calls', () async {
    var detailCalls = 0;
    final lookup = ProductInvoiceLookup(
      listOrders: () async => [
        order('o3', lines: [{'sku': 'OIL-5'}], invoiceId: 'i3'),
        order('o2', lines: [{'sku': 'rice-25-a', 'quantity': 3}], invoiceId: 'i2'),
        order('o1', lines: [{'sku': 'RICE-25'}], invoiceId: 'i1'),
      ],
      orderDetail: (id) async {
        detailCalls++;
        return order(id);
      },
    );
    final invoice = await lookup.latestInvoiceFor(rice);
    expect(invoice?.id, 'i2'); // variant SKU, newer than o1
    expect(detailCalls, 0);
  });

  test('rows without lines: reads details in batches and stops at the match', () async {
    final details = {
      'o5': order('o5', lines: [{'sku': 'OIL-5'}], invoiceId: 'i5'),
      'o4': order('o4', lines: [{'sku': 'RICE-25'}], invoiceId: 'i4'),
      'o3': order('o3', lines: [{'sku': 'RICE-25'}], invoiceId: 'i3'),
      'o2': order('o2', lines: [{'sku': 'RICE-25'}], invoiceId: 'i2'),
      'o1': order('o1', lines: [{'sku': 'RICE-25'}], invoiceId: 'i1'),
    };
    final read = <String>[];
    final lookup = ProductInvoiceLookup(
      batchSize: 2,
      listOrders: () async => details.keys.map((id) => order(id)).toList(),
      orderDetail: (id) async {
        read.add(id);
        return details[id]!;
      },
    );
    expect((await lookup.latestInvoiceFor(rice))?.id, 'i4');
    expect(read, ['o5', 'o4']); // first batch only
  });

  test('a matching order without an invoice yet is skipped', () async {
    final lookup = ProductInvoiceLookup(
      listOrders: () async => [
        order('o2', lines: [{'sku': 'RICE-25'}]), // unpaid, no invoice
        order('o1', lines: [{'sku': 'RICE-25'}], invoiceId: 'i1'),
      ],
      orderDetail: (id) async => id == 'o2' ? order('o2', lines: [{'sku': 'RICE-25'}]) : order(id),
    );
    expect((await lookup.latestInvoiceFor(rice))?.id, 'i1');
  });

  test('a line without a SKU matches by name', () async {
    final lookup = ProductInvoiceLookup(
      listOrders: () async => [
        order('o1', lines: [{'name': 'premium basmati rice 25kg'}], invoiceId: 'i1'),
      ],
      orderDetail: (id) async => order(id),
    );
    expect((await lookup.latestInvoiceFor(rice))?.id, 'i1');
  });

  test('a different SKU never matches by name', () {
    final other = order('o1', lines: [{'sku': 'RICE-50', 'name': 'Premium Basmati Rice 25kg'}], invoiceId: 'i1');
    expect(
      ProductInvoiceLookup.orderHasProduct(other, skus: ProductInvoiceLookup.productSkus(rice), name: 'premium basmati rice 25kg'),
      isFalse,
    );
  });

  test('no match, or a failing detail: null without throwing', () async {
    final lookup = ProductInvoiceLookup(
      listOrders: () async => [order('o2'), order('o1')],
      orderDetail: (id) async => id == 'o2' ? throw Exception('network') : order('o1', lines: [{'sku': 'OIL-5'}], invoiceId: 'i1'),
    );
    expect(await lookup.latestInvoiceFor(rice), isNull);
  });
}
