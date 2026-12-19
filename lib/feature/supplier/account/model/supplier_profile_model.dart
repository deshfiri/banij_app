/// `GET /supplier/profile`: the business details on file. `PATCH` answers
/// with the same object.
library;

String? _text(Object? value) {
  final s = value?.toString().trim();
  return s == null || s.isEmpty || s == 'null' ? null : s;
}

class SupplierProfileModel {
  /// Human reference, e.g. quoted to support.
  final String? reference;
  final String? businessName;

  /// The person Banij deals with.
  final String? contactPersonName;

  /// Registered business address, free text.
  final String? businessAddress;
  final String? email;
  final String? mobile;
  final String? tradeLicenceNumber;
  final String? taxIdentificationNumber;

  /// Preferred language, `en` or `bn`.
  final String locale;

  const SupplierProfileModel({
    this.reference,
    this.businessName,
    this.contactPersonName,
    this.businessAddress,
    this.email,
    this.mobile,
    this.tradeLicenceNumber,
    this.taxIdentificationNumber,
    this.locale = 'en',
  });

  factory SupplierProfileModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : json;
    return SupplierProfileModel(
      reference: _text(data['reference']),
      businessName: _text(data['business_name']),
      contactPersonName: _text(data['contact_person_name']),
      businessAddress: _text(data['business_address']),
      email: _text(data['email']),
      mobile: _text(data['mobile']),
      tradeLicenceNumber: _text(data['trade_licence_number']),
      taxIdentificationNumber: _text(data['tax_identification_number']),
      locale: _text(data['locale']) == 'bn' ? 'bn' : 'en',
    );
  }
}
