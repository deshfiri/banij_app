import 'package:bbnij/feature/business/model/supplier_offer_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses supplier offers and pagination metadata', () {
    final page = SupplierOfferPageModel.fromJson({
      'data': [
        {
          'id': 'offer-1',
          'reference': 'OFF-001',
          'product_name': 'Cotton Shirt',
          'product_slug': 'cotton-shirt',
          'bpc': 'BPC-100',
          'image': 'https://example.test/shirt.jpg',
          'variant': {'label': 'Blue / M', 'sku': 'SHIRT-BL-M'},
          'status': 'active',
          'status_label': 'Active',
          'is_preferred': true,
          'supplier_rate': {
            'amount': '250.00',
            'currency': 'BDT',
            'formatted': '৳250.00',
          },
          'supply_mode': 'ready_stock',
          'supply_mode_label': 'Ready stock',
          'available_quantity': 12,
          'fulfilment_capacity': 20,
          'lead_time_days': 2,
          'origin': 'supplier_listing',
          'origin_label': 'Supplier listing',
          'updated_at': '2026-02-01T10:00:00Z',
        },
      ],
      'links': {'next': 'https://example.test/supplier/offers?page=2'},
      'meta': {'current_page': 1, 'last_page': 2},
    });

    final offer = page.offers.single;
    expect(offer.id, 'offer-1');
    expect(offer.productName, 'Cotton Shirt');
    expect(offer.bpc, 'BPC-100');
    expect(offer.variantSku, 'SHIRT-BL-M');
    expect(offer.isPreferred, isTrue);
    expect(offer.supplierRate?.display, '৳250.00');
    expect(offer.availableQuantity, 12);
    expect(offer.fulfilmentCapacity, 20);
    expect(page.currentPage, 1);
    expect(page.hasMore, isTrue);
    expect(offer.matches('shirt-bl'), isTrue);
  });

  test('handles empty payloads and terminal pagination', () {
    final page = SupplierOfferPageModel.fromJson({
      'data': [],
      'meta': {'current_page': 3, 'last_page': 3},
    });

    expect(page.offers, isEmpty);
    expect(page.hasMore, isFalse);
  });
}
