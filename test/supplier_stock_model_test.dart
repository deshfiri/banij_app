import 'package:bbnij/feature/business/data/supplier_endpoints.dart';
import 'package:bbnij/feature/business/model/supplier_stock_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses supplier stock offers and recent update history', () {
    final offer = SupplierStockOfferModel.fromJson({
      'id': 'offer-1',
      'product_name': 'Cheryl Moon',
      'variant': 'Medium',
      'available_quantity': 12,
      'pending_update': true,
      'recent_updates': [
        {
          'quantity': 2,
          'status': 'pending',
          'created_at': '2026-12-02T00:00:00Z',
        },
        [5, 'approved', '2026-11-30T00:00:00Z'],
      ],
    });

    expect(offer.id, 'offer-1');
    expect(offer.productName, 'Cheryl Moon');
    expect(offer.variant, 'Medium');
    expect(offer.availableQuantity, 12);
    expect(offer.hasPendingUpdate, isTrue);
    expect(offer.recentUpdates, hasLength(2));
    expect(offer.recentUpdates.first.quantity, 2);
    expect(offer.recentUpdates.first.status, 'pending');
    expect(offer.recentUpdates.last.quantity, 5);
    expect(offer.recentUpdates.last.status, 'approved');
  });

  test('builds the stock update endpoint with an encoded offer ID', () {
    expect(
      SupplierEndPoints.stockUpdates('offer/1'),
      '/supplier/offers/offer%2F1/stock-updates',
    );
  });
}
