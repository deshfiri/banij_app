import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../providers/supplier_dashboard_provider.dart';
import 'widgets/partner_network/partner_network_widgets.dart';

/// Partner Network: partner code/link, summary stats, direct members, earnings.
class PartnerNetworkScreen extends StatefulWidget {
  const PartnerNetworkScreen({super.key});

  @override
  State<PartnerNetworkScreen> createState() => _PartnerNetworkScreenState();
}

class _PartnerNetworkScreenState extends State<PartnerNetworkScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SupplierDashboardProvider>().fetchPartnerNetwork();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SupplierDashboardProvider>();
    final isLoading = provider.isLoadingReferrals;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            const HeroPageHeader(
              title: 'Partner Network',
              subtitle:
                  'Your partner code, the businesses in your Partner Network, and what you have earned from the Partner Network programme.',
            ),
            Expanded(child: isLoading ? const PartnerNetworkShimmer() : _buildContent(provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(SupplierDashboardProvider provider) {
    final referralsModel = provider.referralsModel;

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: () => provider.fetchPartnerNetwork(refresh: true),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.maxWidth > 760 ? (constraints.maxWidth - 720) / 2 : 16.w;
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(side, 18.h, side, 28.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PartnerCodeCard(
                  code: referralsModel?.code,
                  link: referralsModel?.link,
                  onRetry: () => provider.fetchPartnerNetwork(refresh: true),
                ),
                UIHelper.verticalSpace(16.h),
                PartnerStatsGrid(summary: referralsModel?.summary),
                UIHelper.verticalSpace(22.h),
                PartnerMembersCard(members: referralsModel?.direct?.data ?? []),
                UIHelper.verticalSpace(14.h),
                PartnerEarningsCard(earnings: referralsModel?.earnings?.data ?? []),
              ],
            ),
          );
        },
      ),
    );
  }
}
