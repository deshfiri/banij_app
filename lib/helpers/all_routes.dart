import 'dart:io';

import 'package:flutter/cupertino.dart';

import 'auth_routing.dart';
import '../feature/shared/account/presentation/account_screen_wrapper.dart';
import '../feature/shared/account/presentation/change_password_screen.dart';
import '../feature/shared/account/presentation/security_screen.dart';
import '../feature/shared/account/presentation/delete_account_screen.dart';
import '../feature/shared/auth/presentation/forgot_password_screen/forgot_password_screen.dart';
import '../feature/shared/auth/presentation/two_factor_challenge_screen.dart';
import '../feature/shared/auth/presentation/login_screen/loginScreen.dart';
import '../feature/shared/auth/presentation/onboarding_screen/onboarding_screen.dart';
import '../feature/partner/auth/presentation/register_screen/registerScreen.dart';
import '../feature/supplier/auth/presentation/supplier_register_screen/supplier_register_screen.dart';
import '../feature/shared/kyc/presentation/kyc_verification_screen.dart';
import '../feature/shared/notification/presentation/notification_screen.dart';
import '../feature/supplier/dashboard/presentation/supplier_dashboard_screen.dart';
import '../feature/supplier/products/presentation/supplier_listings_screen.dart';
import '../feature/supplier/products/presentation/new_supplier_listing_screen.dart';
import '../feature/supplier/products/presentation/supplier_listing_batches_screen.dart';
import '../feature/supplier/products/presentation/new_supplier_listing_batch_screen.dart';
import '../feature/supplier/finance/presentation/supplier_withdrawals_screen.dart';
import '../feature/supplier/finance/presentation/supplier_payout_methods_screen.dart';
import '../feature/supplier/orders/presentation/supplier_allocation_detail_screen.dart';
import '../feature/supplier/orders/presentation/supplier_allocations_screen.dart';
import '../feature/supplier/orders/presentation/supplier_fulfilment_detail_screen.dart';
import '../feature/supplier/orders/presentation/supplier_fulfilment_screen.dart';
import '../feature/supplier/kyc/presentation/supplier_kyc_screen.dart';
import '../feature/supplier/finance/presentation/supplier_payables_screen.dart';
import '../feature/supplier/finance/presentation/supplier_withdrawal_detail_screen.dart';
import '../feature/supplier/finance/presentation/supplier_payable_detail_screen.dart';
import '../feature/supplier/products/presentation/supplier_my_products_screen.dart';
import '../feature/supplier/products/presentation/supplier_offer_detail_screen.dart';
import '../feature/supplier/products/presentation/supplier_stock_screen.dart';
import '../feature/supplier/finance/presentation/supplier_wallet_screen.dart';
import '../feature/supplier/products/presentation/supplier_listing_detail_screen.dart';
import '../feature/supplier/products/model/supplier_listing_model.dart';
import '../feature/supplier/products/presentation/supplier_listing_batch_detail_screen.dart';
import '../feature/supplier/products/presentation/supplier_listing_batch_item_form_screen.dart';
import '../feature/supplier/products/model/supplier_listing_batch_model.dart';
import '../feature/shared/kyc/presentation/verification_history_screen.dart';
import '../feature/partner/business/presentation/partner_network_screen.dart';
import '../feature/shared/address/model/address_model.dart';
import '../feature/partner/dashboard/model/my_product_model.dart';
import '../feature/partner/dashboard/presentation/dashboard_screen.dart';
import '../feature/partner/dashboard/presentation/product_detail_screen.dart';
import '../feature/partner/dashboard/presentation/cart_screen.dart';
import '../feature/partner/dashboard/presentation/activation_checkout_screen.dart';
import '../feature/partner/dashboard/presentation/order_now_screen.dart';
import '../feature/partner/dashboard/presentation/order_detail_screen.dart';
import '../feature/partner/dashboard/presentation/add_website_screen.dart';
import '../feature/partner/dashboard/presentation/website_screen.dart';
import '../feature/shared/address/presentation/add_address_screen.dart';
import '../feature/shared/address/presentation/addresses_screen.dart';
import '../feature/shared/account/presentation/edit_profile_screen.dart';
import '../feature/partner/finance/presentation/wallet_screen.dart';
import '../feature/partner/finance/presentation/withdrawals_screen.dart';
import '../feature/partner/finance/presentation/payout_methods_screen.dart';
import '../feature/partner/package/presentation/packages_screen.dart';
import '../feature/partner/package/presentation/subscription_screen.dart';

final class Routes {
  static final Routes _routes = Routes._internal();
  Routes._internal();
  static Routes get instance => _routes;

  static const String onboardingScreen = '/onboardingScreen';
  static const String loginScreen = '/loginScreen';
  static const String signupScreen = '/signupScreen';
  static const String forgotPasswordScreen = '/forgotPasswordScreen';
  static const String supplierRegisterScreen = '/supplierRegisterScreen';
  static const String supplierDashboardScreen = '/supplierDashboardScreen';
  static const String supplierListingsScreen = '/supplierListings';
  static const String supplierMyProductsScreen = '/supplierMyProducts';
  static const String supplierStockScreen = '/supplierStock';
  static const String newSupplierListingScreen = '/newSupplierListing';
  static const String supplierListingDetailScreen = '/supplierListingDetail';
  static const String supplierListingBatchesScreen = '/supplierListingBatches';
  static const String newSupplierListingBatchScreen =
      '/newSupplierListingBatch';
  static const String supplierListingBatchDetailScreen =
      '/supplierListingBatchDetail';
  static const String supplierListingBatchItemFormScreen =
      '/supplierListingBatchItemForm';
  static const String kycVerificationScreen = '/kycVerificationScreen';
  static const String notificationScreen = '/notificationScreen';
  static const String verificationHistoryScreen = '/verificationHistoryScreen';
  static const String subscriptionScreen = '/subscriptionScreen';
  static const String packagesScreen = '/packagesScreen';
  static const String activationCheckoutScreen = '/activationCheckoutScreen';
  static const String accountScreen = '/accountScreen';
  static const String changePasswordScreen = '/changePasswordScreen';
  static const String securityScreen = '/securityScreen';
  static const String deleteAccountScreen = '/deleteAccountScreen';
  static const String dashboardScreen = '/dashboardScreen';
  static const String productDetailScreen = '/productDetailScreen';
  static const String cartScreen = '/cartScreen';
  static const String orderNowScreen = '/orderNowScreen';
  static const String addWebsiteScreen = '/addWebsiteScreen';
  static const String websiteScreen = '/websiteScreen';
  static const String addAddressScreen = '/addAddressScreen';
  static const String walletScreen = '/walletScreen';
  static const String supplierWalletScreen = '/supplierWallet';
  static const String withdrawalsScreen = '/withdrawalsScreen';
  static const String supplierWithdrawalsScreen = '/supplierWithdrawals';
  static const String supplierPayoutMethodsScreen = '/supplierPayoutMethods';
  static const String supplierPayablesScreen = '/supplierPayables';
  static const String supplierKycScreen = '/supplierKyc';
  static const String supplierAllocationsScreen = '/supplierAllocations';
  static const String supplierFulfilmentScreen = '/supplierFulfilment';
  static const String supplierAllocationDetailScreen = '/supplierAllocationDetail';
  static const String supplierFulfilmentDetailScreen = '/supplierFulfilmentDetail';
  static const String supplierWithdrawalDetailScreen = '/supplierWithdrawalDetail';
  static const String supplierPayableDetailScreen = '/supplierPayableDetail';
  static const String supplierOfferDetailScreen = '/supplierOfferDetail';
  static const String payoutMethodsScreen = '/payoutMethodsScreen';
  static const String twoFactorChallengeScreen = '/twoFactorChallengeScreen';
  static const String addressesScreen = '/addressesScreen';
  static const String editProfileScreen = '/editProfileScreen';
  static const String partnerNetworkScreen = '/partnerNetworkScreen';
  static const String orderDetailScreen = '/orderDetailScreen';
}

final class RouteGenerator {
  /// Login instead of a dashboard when there is no session, and the
  /// account's own dashboard when the other kind is asked for.
  static Route<dynamic>? _sessionGuard(RouteSettings settings) {
    final name = settings.name;
    if (name != Routes.dashboardScreen &&
        name != Routes.supplierDashboardScreen) {
      return null;
    }
    if (!AuthRouting.hasSession) {
      const login = RouteSettings(name: Routes.loginScreen);
      return Platform.isAndroid
          ? _AdvancedTransitionRoute(
              widget: const LoginScreen(),
              settings: login,
            )
          : CupertinoPageRoute(
              builder: (context) => const LoginScreen(),
              settings: login,
            );
    }
    final isSupplier = AuthRouting.hasSupplierSession;
    if (name == Routes.supplierDashboardScreen && !isSupplier) {
      return generateRoute(
        RouteSettings(
          name: Routes.dashboardScreen,
          arguments: settings.arguments,
        ),
      );
    }
    if (name == Routes.dashboardScreen && isSupplier) {
      return generateRoute(
        RouteSettings(
          name: Routes.supplierDashboardScreen,
          arguments: settings.arguments,
        ),
      );
    }
    return null;
  }

  static final RouteGenerator _routeGenerator = RouteGenerator._internal();
  RouteGenerator._internal();
  static RouteGenerator get instance => _routeGenerator;

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    // Dashboards never open without a real signed-in session of the right
    // kind — whatever screen or flow asks for them.
    final guarded = _sessionGuard(settings);
    if (guarded != null) return guarded;

    switch (settings.name) {
      case Routes.onboardingScreen:
        return Platform.isAndroid
            ? _AdvancedTransitionRoute(
                widget: const OnboardingScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const OnboardingScreen(),
                settings: settings,
              );
      case Routes.loginScreen:
        return Platform.isAndroid
            ? _AdvancedTransitionRoute(
                widget: const LoginScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const LoginScreen(),
                settings: settings,
              );
      case Routes.signupScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const RegisterScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const RegisterScreen(),
                settings: settings,
              );
      case Routes.forgotPasswordScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const ForgotPasswordScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const ForgotPasswordScreen(),
                settings: settings,
              );
      case Routes.supplierRegisterScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SupplierRegisterScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SupplierRegisterScreen(),
                settings: settings,
              );
      case Routes.supplierDashboardScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SupplierDashboardScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SupplierDashboardScreen(),
                settings: settings,
              );
      case Routes.supplierListingsScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SupplierListingsScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SupplierListingsScreen(),
                settings: settings,
              );
      case Routes.supplierMyProductsScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SupplierMyProductsScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SupplierMyProductsScreen(),
                settings: settings,
              );
      case Routes.supplierStockScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SupplierStockScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SupplierStockScreen(),
                settings: settings,
              );
      case Routes.newSupplierListingScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const NewSupplierListingScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const NewSupplierListingScreen(),
                settings: settings,
              );
      case Routes.supplierListingDetailScreen:
        final listing = settings.arguments is SupplierListingModel
            ? settings.arguments as SupplierListingModel
            : const SupplierListingModel(
                id: '',
                reference: '',
                productName: '',
                status: 'draft',
                statusLabel: 'Draft',
                updatedAt: '',
              );
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: SupplierListingDetailScreen(listing: listing),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) =>
                    SupplierListingDetailScreen(listing: listing),
                settings: settings,
              );
      case Routes.supplierListingBatchesScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SupplierListingBatchesScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SupplierListingBatchesScreen(),
                settings: settings,
              );
      case Routes.newSupplierListingBatchScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const NewSupplierListingBatchScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const NewSupplierListingBatchScreen(),
                settings: settings,
              );
      case Routes.supplierListingBatchDetailScreen:
        final batch = settings.arguments is SupplierListingBatchModel
            ? settings.arguments as SupplierListingBatchModel
            : const SupplierListingBatchModel(
                reference: '',
                title: '',
                products: 0,
                status: 'Draft',
                updatedAt: '',
              );
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: SupplierListingBatchDetailScreen(batch: batch),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) =>
                    SupplierListingBatchDetailScreen(batch: batch),
                settings: settings,
              );
      case Routes.supplierListingBatchItemFormScreen:
        final arguments =
            settings.arguments as SupplierListingBatchItemFormArgs;
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: SupplierListingBatchItemFormScreen(
                  lotId: arguments.lotId,
                  item: arguments.item,
                ),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => SupplierListingBatchItemFormScreen(
                  lotId: arguments.lotId,
                  item: arguments.item,
                ),
                settings: settings,
              );
      case Routes.kycVerificationScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const KycVerificationScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const KycVerificationScreen(),
                settings: settings,
              );
      case Routes.notificationScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const NotificationScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const NotificationScreen(),
                settings: settings,
              );
      case Routes.verificationHistoryScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const VerificationHistoryScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const VerificationHistoryScreen(),
                settings: settings,
              );
      case Routes.subscriptionScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SubscriptionScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SubscriptionScreen(),
                settings: settings,
              );
      case Routes.activationCheckoutScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const ActivationCheckoutScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const ActivationCheckoutScreen(),
                settings: settings,
              );
      case Routes.packagesScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const PackagesScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const PackagesScreen(),
                settings: settings,
              );
      case Routes.accountScreen:
        final initialTab = settings.arguments as String?;
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: AccountScreen(initialTab: initialTab),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => AccountScreen(initialTab: initialTab),
                settings: settings,
              );
      case Routes.securityScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SecurityScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SecurityScreen(),
                settings: settings,
              );
      case Routes.changePasswordScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const ChangePasswordScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const ChangePasswordScreen(),
                settings: settings,
              );
      case Routes.deleteAccountScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const DeleteAccountScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const DeleteAccountScreen(),
                settings: settings,
              );
      case Routes.dashboardScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const DashboardScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const DashboardScreen(),
                settings: settings,
              );
      case Routes.productDetailScreen:
        final args = ProductDetailArgs.from(settings.arguments);
        final screen = ProductDetailScreen(
          product: args?.product,
          isOwned: args?.isOwned ?? false,
        );
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(widget: screen, settings: settings)
            : CupertinoPageRoute(
                builder: (context) => screen,
                settings: settings,
              );
      case Routes.cartScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const CartScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const CartScreen(),
                settings: settings,
              );
      case Routes.orderNowScreen:
        final product = settings.arguments as ProductItemModel?;
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: OrderNowScreen(product: product),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => OrderNowScreen(product: product),
                settings: settings,
              );
      case Routes.orderDetailScreen:
        final orderId = settings.arguments as String? ?? '1';
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: OrderDetailScreen(orderId: orderId),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => OrderDetailScreen(orderId: orderId),
                settings: settings,
              );
      case Routes.addWebsiteScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const AddWebsiteScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const AddWebsiteScreen(),
                settings: settings,
              );
      case Routes.websiteScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const WebsiteScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const WebsiteScreen(),
                settings: settings,
              );
      case Routes.addAddressScreen:
        final address = settings.arguments as AddressItemModel?;
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: AddAddressScreen(
                  address: address,
                  isSupplier: AuthRouting.hasSupplierSession,
                ),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => AddAddressScreen(
                  address: address,
                  isSupplier: AuthRouting.hasSupplierSession,
                ),
                settings: settings,
              );
      case Routes.walletScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: AuthRouting.hasSupplierSession
                    ? const SupplierWalletScreen()
                    : const WalletScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => AuthRouting.hasSupplierSession
                    ? const SupplierWalletScreen()
                    : const WalletScreen(),
                settings: settings,
              );
      case Routes.withdrawalsScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const WithdrawalsScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const WithdrawalsScreen(),
                settings: settings,
              );
      case Routes.supplierWithdrawalsScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SupplierWithdrawalsScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SupplierWithdrawalsScreen(),
                settings: settings,
              );
      case Routes.supplierPayoutMethodsScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SupplierPayoutMethodsScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SupplierPayoutMethodsScreen(),
                settings: settings,
              );
      case Routes.supplierPayablesScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SupplierPayablesScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SupplierPayablesScreen(),
                settings: settings,
              );
      case Routes.supplierKycScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SupplierKycScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SupplierKycScreen(),
                settings: settings,
              );
      case Routes.supplierAllocationsScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SupplierAllocationsScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SupplierAllocationsScreen(),
                settings: settings,
              );
      case Routes.supplierFulfilmentScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const SupplierFulfilmentScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const SupplierFulfilmentScreen(),
                settings: settings,
              );
      case Routes.supplierAllocationDetailScreen:
        final id = settings.arguments is String ? settings.arguments as String : '';
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: SupplierAllocationDetailScreen(allocationId: id),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => SupplierAllocationDetailScreen(allocationId: id),
                settings: settings,
              );
      case Routes.supplierFulfilmentDetailScreen:
        final id = settings.arguments is String ? settings.arguments as String : '';
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: SupplierFulfilmentDetailScreen(commitmentId: id),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => SupplierFulfilmentDetailScreen(commitmentId: id),
                settings: settings,
              );
      case Routes.supplierWithdrawalDetailScreen:
        final id = settings.arguments is String ? settings.arguments as String : '';
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: SupplierWithdrawalDetailScreen(withdrawalId: id),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => SupplierWithdrawalDetailScreen(withdrawalId: id),
                settings: settings,
              );
      case Routes.supplierPayableDetailScreen:
        final payableId = settings.arguments is String
            ? settings.arguments as String
            : '';
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: SupplierPayableDetailScreen(payableId: payableId),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) =>
                    SupplierPayableDetailScreen(payableId: payableId),
                settings: settings,
              );
      case Routes.supplierOfferDetailScreen:
        final offerId = settings.arguments is String
            ? settings.arguments as String
            : '';
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: SupplierOfferDetailScreen(offerId: offerId),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) =>
                    SupplierOfferDetailScreen(offerId: offerId),
                settings: settings,
              );
      case Routes.payoutMethodsScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const PayoutMethodsScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const PayoutMethodsScreen(),
                settings: settings,
              );
      case Routes.twoFactorChallengeScreen:
        final challengeToken = settings.arguments as String? ?? '';
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: TwoFactorChallengeScreen(
                  challengeToken: challengeToken,
                ),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) =>
                    TwoFactorChallengeScreen(challengeToken: challengeToken),
                settings: settings,
              );
      case Routes.addressesScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: AddressesScreen(
                  isSupplier: AuthRouting.hasSupplierSession,
                ),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) =>
                    AddressesScreen(isSupplier: AuthRouting.hasSupplierSession),
                settings: settings,
              );
      case Routes.editProfileScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: EditProfileScreen(isSupplier: AuthRouting.hasSupplierSession),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => EditProfileScreen(isSupplier: AuthRouting.hasSupplierSession),
                settings: settings,
              );
      case Routes.partnerNetworkScreen:
        return Platform.isAndroid
            ? _LightningFastTransitionRoute(
                widget: const PartnerNetworkScreen(),
                settings: settings,
              )
            : CupertinoPageRoute(
                builder: (context) => const PartnerNetworkScreen(),
                settings: settings,
              );
    }

    return null;
  }
}

class _LightningFastTransitionRoute extends PageRouteBuilder {
  final Widget widget;
  @override
  final RouteSettings settings;

  _LightningFastTransitionRoute({required this.widget, required this.settings})
    : super(
        settings: settings,
        transitionDuration: const Duration(milliseconds: 120),
        reverseTransitionDuration: const Duration(milliseconds: 100),
        pageBuilder: (context, animation, secondaryAnimation) => widget,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      );
}

class _AdvancedTransitionRoute extends PageRouteBuilder {
  final Widget widget;
  @override
  final RouteSettings settings;

  _AdvancedTransitionRoute({required this.widget, required this.settings})
    : super(
        settings: settings,
        transitionDuration: const Duration(milliseconds: 500),
        reverseTransitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) => widget,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const curve = Curves.easeInOutCubic;

          var slideTween = Tween(
            begin: const Offset(0.0, 0.08),
            end: Offset.zero,
          ).chain(CurveTween(curve: curve));

          var fadeTween = Tween<double>(
            begin: 0.0,
            end: 1.0,
          ).chain(CurveTween(curve: curve));

          var scaleTween = Tween<double>(
            begin: 0.95,
            end: 1.0,
          ).chain(CurveTween(curve: curve));

          return SlideTransition(
            position: animation.drive(slideTween),
            child: ScaleTransition(
              scale: animation.drive(scaleTween),
              child: FadeTransition(
                opacity: animation.drive(fadeTween),
                child: child,
              ),
            ),
          );
        },
      );
}

class ScreenTitle extends StatelessWidget {
  final Widget widget;

  const ScreenTitle({super.key, required this.widget});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: .5, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.bounceIn,
      builder: (context, value, child) {
        return Opacity(opacity: value, child: child);
      },
      child: widget,
    );
  }
}
