import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common_widget/empty_state_widget.dart';
import '../../../common_widget/hero_page_header.dart';
import '../../../constants/color.dart';
import '../../../helpers/ui_helpers.dart';
import '../data/supplier_withdrawal_api.dart';
import '../model/supplier_withdrawal_model.dart';

class SupplierPayoutMethodsScreen extends StatefulWidget {
  const SupplierPayoutMethodsScreen({super.key});

  @override
  State<SupplierPayoutMethodsScreen> createState() =>
      _SupplierPayoutMethodsScreenState();
}

class _SupplierPayoutMethodsScreenState
    extends State<SupplierPayoutMethodsScreen> {
  static const String _intro =
      'Where your withdrawals are paid. Only the last four digits are ever shown again after saving.';

  SupplierWithdrawalOptionsModel _options =
      const SupplierWithdrawalOptionsModel();
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOptions();
  }

  Future<void> _fetchOptions({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final options = await SupplierWithdrawalApi.instance.fetchOptions();
      if (mounted) {
        setState(() {
          _options = options;
          _error = null;
        });
      }
    } catch (error) {
      debugPrint('Supplier payout methods request failed: $error');
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final methods = _options.methods;

    return Scaffold(
      backgroundColor: AppColorsTheme.background(context),
      body: Column(
        children: [
          HeroPageHeader(
            title: 'Payout methods'.tr,
            subtitle: _intro.tr,
            scaleOverride: 1,
          ),
          Expanded(
            child: RefreshIndicator(
              color: primaryOrange,
              onRefresh: () => _fetchOptions(showLoader: false),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 28.h),
                children: [
                  if (_isLoading)
                    for (var index = 0; index < 2; index++) ...[
                      if (index > 0) UIHelper.verticalSpace(10.h),
                      _SupplierPayoutMethodShimmer(),
                    ]
                  else if (_error != null)
                    SizedBox(
                      height: 260.h,
                      child: EmptyStateWidget(
                        icon: Icons.error_outline_rounded,
                        message: 'Could not load payout methods'.tr,
                        subtitle: _error,
                      ),
                    )
                  else if (methods.isEmpty)
                    SizedBox(
                      height: 260.h,
                      child: EmptyStateWidget(
                        icon: Icons.account_balance_wallet_outlined,
                        message: 'No payout methods available'.tr,
                      ),
                    )
                  else
                    for (var index = 0; index < methods.length; index++) ...[
                      if (index > 0) UIHelper.verticalSpace(10.h),
                      _SupplierPayoutMethodTile(method: methods[index]),
                    ],
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: const _SupplierAddMethodButton(),
    );
  }
}

class _SupplierAddMethodButton extends StatelessWidget {
  const _SupplierAddMethodButton();

  @override
  Widget build(BuildContext context) {
    final scale = heroScale(context);

    return Semantics(
      label: 'Add payout method',
      button: true,
      enabled: false,
      child: SizedBox(
        width: 56 * scale,
        height: 56 * scale,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: primaryOrange,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: primaryOrange.withValues(alpha: 0.3),
                blurRadius: 12 * scale,
                offset: Offset(0, 4 * scale),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.add_rounded,
              size: 28 * scale,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _SupplierPayoutMethodTile extends StatelessWidget {
  final SupplierPayoutMethodModel method;

  const _SupplierPayoutMethodTile({required this.method});

  @override
  Widget build(BuildContext context) {
    final title = method.label.isNotEmpty
        ? method.label
        : method.typeLabel.isNotEmpty
        ? method.typeLabel
        : 'Payout method';
    final details = [
      if (method.typeLabel.isNotEmpty && method.typeLabel != title)
        method.typeLabel,
      if (method.maskedNumber.isNotEmpty) method.maskedNumber,
    ].join('  •  ');
    final icon = method.typeLabel.toLowerCase().contains('bank')
        ? Icons.account_balance_rounded
        : Icons.account_balance_wallet_rounded;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.cardBg(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: method.isDefault
              ? primaryOrange
              : AppColorsTheme.borderColor(context),
          width: method.isDefault ? 1.2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52.w,
            height: 52.w,
            decoration: BoxDecoration(
              color: primaryOrange.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 24.sp, color: primaryOrange),
          ),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8.w,
                  runSpacing: 4.h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColorsTheme.textMainColor(context),
                      ),
                    ),
                    if (method.isDefault) const _SupplierDefaultBadge(),
                  ],
                ),
                if (details.isNotEmpty) ...[
                  UIHelper.verticalSpace(4.h),
                  Text(
                    details,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColorsTheme.textMutedColor(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SupplierDefaultBadge extends StatelessWidget {
  const _SupplierDefaultBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: primaryOrange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        'Default'.tr,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
          color: primaryOrange,
        ),
      ),
    );
  }
}

class _SupplierPayoutMethodShimmer extends StatelessWidget {
  const _SupplierPayoutMethodShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84.h,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColorsTheme.shimmerBase(context),
        borderRadius: BorderRadius.circular(18.r),
      ),
    );
  }
}
