class SupplierListingModel {
  final String id;
  final String reference;
  final String productName;
  final String status;
  final String statusLabel;
  final String updatedAt;

  const SupplierListingModel({
    required this.id,
    required this.reference,
    required this.productName,
    required this.status,
    required this.statusLabel,
    required this.updatedAt,
  });

  factory SupplierListingModel.fromJson(Map<String, dynamic> json) {
    final product = json['product'];
    final productName = product is Map
        ? (product['name'] ?? product['title'] ?? product['product_name'])
        : (json['product_name'] ?? json['name']);
    final status = (json['status'] ?? json['listing_status'] ?? '').toString();

    return SupplierListingModel(
      id: (json['id'] ?? json['uuid'] ?? '').toString(),
      reference:
          (json['reference'] ??
                  json['reference_number'] ??
                  json['listing_reference'] ??
                  json['code'] ??
                  '')
              .toString(),
      productName: productName?.toString().trim().isNotEmpty == true
          ? productName.toString()
          : 'Unnamed product',
      status: status,
      statusLabel: (json['status_label'] ?? json['statusLabel'] ?? status)
          .toString(),
      updatedAt:
          (json['updated_at'] ?? json['updatedAt'] ?? json['created_at'] ?? '')
              .toString(),
    );
  }

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    return reference.toLowerCase().contains(needle) ||
        productName.toLowerCase().contains(needle) ||
        statusLabel.toLowerCase().contains(needle);
  }
}
