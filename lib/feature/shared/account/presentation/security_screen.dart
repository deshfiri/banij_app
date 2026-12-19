import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../helpers/home_navigation.dart';
import '../../../../networks/api_access.dart';
import '../model/security_model.dart';
import 'widgets/account_menu.dart';
import 'widgets/account_security_section.dart';

/// Account security as its own screen (opened from the user bottom bar's
/// centre button): the same layout and content as Account › Security, with
/// its own `GET /security` load. The header's Home button returns to the
/// dashboard on its Home tab.
class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final ValueNotifier<int> _refresh = ValueNotifier<int>(0);
  SecurityModel? _model;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _refresh.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final model = await securityRxObj.fetchSecurityRules();
      if (!mounted) return;
      _model = model;
    } catch (_) {
      // The section shows its own empty state.
    } finally {
      if (mounted) {
        _isLoading = false;
        _refresh.value++;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AccountSectionScreen(
      title: 'security'.tr,
      subtitle: 'security_desc'.tr,
      refresh: _refresh,
      leadingIcon: Icons.home_rounded,
      leadingTooltip: 'dashboard'.tr,
      onLeading: () => HomeNavigation.goToDashboardHome(context),
      builder: (_) => AccountSecuritySection(isLoading: _isLoading, securityModel: _model),
    );
  }
}
