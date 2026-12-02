class SupplierListingBatchModel {
  final String reference;
  final String title;
  final int products;
  final String status;
  final String updatedAt;

  const SupplierListingBatchModel({
    required this.reference,
    required this.title,
    required this.products,
    required this.status,
    required this.updatedAt,
  });

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    return reference.toLowerCase().contains(needle) ||
        title.toLowerCase().contains(needle) ||
        status.toLowerCase().contains(needle);
  }
}
