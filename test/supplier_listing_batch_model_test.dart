import 'package:bbnij/feature/business/model/supplier_listing_batch_model.dart';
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
}
