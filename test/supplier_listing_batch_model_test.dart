import 'package:bbnij/feature/business/model/supplier_listing_batch_model.dart';
import 'package:bbnij/feature/business/data/supplier_endpoints.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses listing batch response fields and item_count', () {
    final batch = SupplierListingBatchModel.fromJson({
      'id': '01M8K9DVH1SKQQZYHBP9QR4VCF',
      'reference': 'SLL-261129-GT3HEV8D',
      'title': 'test batch',
      'status': 'approved',
      'status_label': 'Approved',
      'status_tone': 'success',
      'item_count': 1,
      'submitted_at': '2026-11-29T15:17:18+06:00',
      'updated_at': '2026-12-03T10:40:35+06:00',
    });

    expect(batch.id, '01M8K9DVH1SKQQZYHBP9QR4VCF');
    expect(batch.reference, 'SLL-261129-GT3HEV8D');
    expect(batch.title, 'test batch');
    expect(batch.status, 'approved');
    expect(batch.statusLabel, 'Approved');
    expect(batch.statusTone, 'success');
    expect(batch.products, 1);
    expect(batch.submittedAt, '2026-11-29T15:17:18+06:00');
    expect(batch.updatedAt, '2026-12-03T10:40:35+06:00');
  });

  test('falls back to nested product count when item_count is absent', () {
    final batch = SupplierListingBatchModel.fromJson({
      'reference': 'SLL-001',
      'title': 'Batch',
      'status': 'draft',
      'products': [
        {'id': 'product-1'},
        {'id': 'product-2'},
      ],
      'updated_at': '2026-12-02T17:38:33+06:00',
    });

    expect(batch.products, 2);
  });

  test('parses batch product fields and editable variant values', () {
    final item = SupplierListingBatchItem.fromJson({
      'id': 'entry-1',
      'product_name': 'Cotton Shirt',
      'description': 'Soft cotton',
      'category_id': 'cat-1',
      'category_suggestion': 'Clothing',
      'brand_id': 'brand-1',
      'brand_suggestion': 'Local brand',
      'supplier_note': 'Review note',
      'items': [
        {
          'id': 'variant-1',
          'variant_label': 'Blue / M',
          'supplier_sku': 'SKU-001',
          'supplier_rate': {
            'amount': '1000.00',
            'currency': 'BDT',
            'formatted': '৳1,000.00',
          },
          'currency_code': 'BDT',
          'supply_mode': 'on_demand',
          'available_quantity': 0,
          'minimum_supply_quantity': 1,
          'lead_time_days': 3,
          'expected_availability_at': '2026-12-03T08:43:10.455Z',
          'fulfilment_capacity': 10,
          'attribute_value_ids': ['attr-1'],
          'proposed_ships_by_box': false,
          'proposed_is_fragile': false,
        },
      ],
    });

    final variant = item.variants.single;
    expect(item.categoryId, 'cat-1');
    expect(item.brandId, 'brand-1');
    expect(item.supplierNote, 'Review note');
    expect(variant.rate, '1000.00');
    expect(variant.rateDisplay, '৳1,000.00');
    expect(variant.supplyMode, 'on_demand');
    expect(variant.minimumSupplyQuantity, '1');
    expect(variant.leadTimeDays, '3');
    expect(variant.attributeValueIds, ['attr-1']);
    expect(variant.proposedShipsByBox, isFalse);
    expect(variant.proposedIsFragile, isFalse);
  });

  test('builds the listing-batch item and archive endpoints', () {
    expect(
      SupplierEndPoints.archiveListingBatch('lot 1'),
      '/supplier/listing-lots/lot%201/archive',
    );
    expect(
      SupplierEndPoints.listingBatchItems('lot 1'),
      '/supplier/listing-lots/lot%201/items',
    );
    expect(
      SupplierEndPoints.listingBatchItem('lot 1', 'item/1'),
      '/supplier/listing-lots/lot%201/items/item%2F1',
    );
    expect(
      SupplierEndPoints.archiveListingBatchItem('lot 1', 'item/1'),
      '/supplier/listing-lots/lot%201/items/item%2F1/archive',
    );
  });
}
