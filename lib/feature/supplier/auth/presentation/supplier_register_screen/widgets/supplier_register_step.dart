import 'package:flutter/material.dart';

/// Icon, title key and subtitle key for each supplier registration step's
/// section card.
class SupplierRegisterStep {
  final IconData icon;
  final String titleKey;
  final String subtitleKey;

  const SupplierRegisterStep(this.icon, this.titleKey, this.subtitleKey);

  static const List<SupplierRegisterStep> all = [
    SupplierRegisterStep(Icons.business_rounded, 'business_information', 'business_info_subtitle'),
    SupplierRegisterStep(Icons.email_outlined, 'contact_and_documents', 'contact_and_documents_subtitle'),
    SupplierRegisterStep(Icons.lock_outline_rounded, 'account_security', 'account_security_subtitle'),
  ];

  /// The step for a 1-based [step] number, clamped to the known steps.
  static SupplierRegisterStep of(int step) => all[(step - 1).clamp(0, all.length - 1)];
}
