import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../networks/api_access.dart';
import '../../../../../providers/supplier_dashboard_provider.dart';
import '../../../../shared/auth/model/response_model.dart';
import '../../model/supplier_profile_model.dart';

/// Who the signed-in supplier is, as the headers show it: the contact
/// person, business, email and approval status. Only API data, never a
/// placeholder: a field is null until it has loaded.
class SupplierIdentity {
  final String? name;
  final String? businessName;
  final String? email;
  final String? statusLabel;
  final String? statusTone;

  const SupplierIdentity({this.name, this.businessName, this.email, this.statusLabel, this.statusTone});

  /// The saved profile (`/supplier/profile`, current right after an edit)
  /// first, then the account (`/supplier/auth/me`, which also has the
  /// status).
  factory SupplierIdentity.of(SupplierProfileModel? profile, SupplierAccountModel? account) => SupplierIdentity(
    name: _first([
      profile?.contactPersonName,
      account?.contactPersonName,
      profile?.businessName,
      account?.businessName,
    ]),
    businessName: _first([profile?.businessName, account?.businessName]),
    email: _first([profile?.email, account?.email]),
    statusLabel: _first([account?.statusLabel, account?.status]),
    statusTone: _first([account?.statusTone, account?.status]),
  );

  static String? _first(List<String?> values) {
    for (final v in values) {
      if (v != null && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }
}

/// Builds with the [SupplierIdentity], loading the supplier profile if no
/// screen has yet, and rebuilding when it or the dashboard's account
/// changes (e.g. after Edit profile).
class SupplierIdentityBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, SupplierIdentity identity) builder;

  const SupplierIdentityBuilder({super.key, required this.builder});

  @override
  State<SupplierIdentityBuilder> createState() => _SupplierIdentityBuilderState();
}

class _SupplierIdentityBuilderState extends State<SupplierIdentityBuilder> {
  @override
  void initState() {
    super.initState();
    supplierProfileRxObj.ensureProfile().ignore();
  }

  @override
  Widget build(BuildContext context) {
    // Null outside the app's providers.
    final account = context.watch<SupplierDashboardProvider?>()?.data?.profile;
    return StreamBuilder<SupplierProfileModel>(
      stream: supplierProfileRxObj.profileData,
      builder: (context, snapshot) {
        final profile = supplierProfileRxObj.isLoaded ? snapshot.data : null;
        return widget.builder(context, SupplierIdentity.of(profile, account));
      },
    );
  }
}
