import '../feature/shared/account/data/account_rx.dart';
import '../feature/shared/account/data/language_locale_rx.dart';
import '../feature/shared/account/data/security_rx.dart';
import '../feature/shared/auth/data/forgot_password_rx.dart';
import '../feature/shared/auth/data/login_rx.dart';
import '../feature/shared/auth/data/logout_rx.dart';
import '../feature/shared/auth/data/register_rx.dart';
import '../feature/shared/auth/data/two_factor_challenge_rx.dart';
import '../feature/partner/business/data/business_rx.dart';
import '../feature/shared/kyc/data/kyc_rx.dart';
import '../feature/partner/business/data/referrals_rx.dart';
import '../feature/supplier/account/data/supplier_profile_rx.dart';
import '../feature/supplier/address/data/supplier_address_rx.dart';
import '../feature/supplier/orders/data/supplier_allocation_rx.dart';
import '../feature/supplier/dashboard/data/supplier_dashboard_rx.dart';
import '../feature/supplier/orders/data/supplier_fulfilment_rx.dart';
import '../feature/supplier/kyc/data/supplier_kyc_rx.dart';
import '../feature/supplier/notification/data/supplier_notification_rx.dart';
import '../feature/supplier/products/data/supplier_listing_batch_rx.dart';
import '../feature/supplier/products/data/supplier_listing_rx.dart';
import '../feature/supplier/products/data/supplier_offer_rx.dart';
import '../feature/supplier/finance/data/supplier_payable_rx.dart';
import '../feature/supplier/products/data/supplier_stock_rx.dart';
import '../feature/supplier/finance/data/supplier_wallet_rx.dart';
import '../feature/supplier/finance/data/supplier_withdrawal_rx.dart';
import '../feature/shared/kyc/data/verification_history_rx.dart';
import '../feature/partner/customers/data/customer_rx.dart';
import '../feature/shared/address/data/address_rx.dart';
import '../feature/partner/dashboard/data/catalog_rx.dart';
import '../feature/partner/dashboard/data/checkout_rx.dart';
import '../feature/shared/dashboard/data/current_user_rx.dart';
import '../feature/partner/dashboard/data/dashboard_rx.dart';
import '../feature/shared/address/data/location_child_rx.dart';
import '../feature/shared/address/data/location_division_rx.dart';
import '../feature/partner/dashboard/data/onboarding_rx.dart';
import '../feature/partner/dashboard/data/order_rx.dart';
import '../feature/partner/dashboard/data/payment_rx.dart';
import '../feature/partner/dashboard/data/product_rx.dart';
import '../feature/partner/dashboard/data/website_rx.dart';
import '../feature/partner/dashboard/data/wholesale_cart_rx.dart';
import '../feature/partner/dashboard/data/wholesale_checkout_rx.dart';
import '../feature/partner/dashboard/data/wholesale_order_payment_rx.dart';
import '../feature/partner/finance/data/bank_branch_rx.dart';
import '../feature/partner/finance/data/bank_rx.dart';
import '../feature/partner/finance/data/invoice_detail_rx.dart';
import '../feature/partner/finance/data/invoice_rx.dart';
import '../feature/partner/finance/data/receipt_rx.dart';
import '../feature/partner/finance/data/request_withdrawal_rx.dart';
import '../feature/partner/finance/data/wallet_balance_rx.dart';
import '../feature/partner/finance/data/wallet_top_up_rx.dart';
import '../feature/partner/finance/data/wallet_transaction_rx.dart';
import '../feature/partner/finance/data/wallet_transaction_detail_rx.dart';
import '../feature/partner/finance/data/withdrawal_list_rx.dart';
import '../feature/partner/finance/data/withdrawal_options_rx.dart';
import '../feature/shared/notification/data/notification_rx.dart';
import '../feature/partner/package/data/package_rx.dart';
import '../feature/partner/package/data/subscription_rx.dart';
import '../feature/partner/website/data/partner_website_rx.dart';

LoginRx loginRxObj = LoginRx();

RegisterRx registerRxObj = RegisterRx();

LogoutRx logoutRxObj = LogoutRx();

ForgotPasswordRx forgotPasswordRxObj = ForgotPasswordRx();

AccountRx accountRxObj = AccountRx();

SecurityRx securityRxObj = SecurityRx();

DashboardRx dashboardRxObj = DashboardRx();

BusinessRx businessRxObj = BusinessRx();

PackageRx packageRxObj = PackageRx();

NotificationRx notificationRxObj = NotificationRx();

KycRx kycRxObj = KycRx();
VerificationHistoryRx verificationHistoryRxObj = VerificationHistoryRx();

SupplierDashboardRx supplierDashboardRxObj = SupplierDashboardRx.instance;
SupplierWalletRx supplierWalletRxObj = SupplierWalletRx.instance;
SupplierListingRx supplierListingRxObj = SupplierListingRx.instance;
SupplierListingBatchRx supplierListingBatchRxObj = SupplierListingBatchRx.instance;
SupplierOfferRx supplierOfferRxObj = SupplierOfferRx.instance;
SupplierStockRx supplierStockRxObj = SupplierStockRx.instance;
SupplierPayableRx supplierPayableRxObj = SupplierPayableRx.instance;
SupplierWithdrawalRx supplierWithdrawalRxObj = SupplierWithdrawalRx.instance;
SupplierAllocationRx supplierAllocationRxObj = SupplierAllocationRx.instance;
SupplierFulfilmentRx supplierFulfilmentRxObj = SupplierFulfilmentRx.instance;
SupplierNotificationRx supplierNotificationRxObj = SupplierNotificationRx.instance;
SupplierKycRx supplierKycRxObj = SupplierKycRx.instance;
SupplierAddressRx supplierAddressRxObj = SupplierAddressRx.instance;
SupplierProfileRx supplierProfileRxObj = SupplierProfileRx.instance;

MyProductRx myProductRxObj = MyProductRx();
OrderRx orderRxObj = OrderRx();
PaymentRx paymentRxObj = PaymentRx();
WebsiteRx websiteRxObj = WebsiteRx();
AddressRx addressRxObj = AddressRx();
LocationDivisionRx locationDivisionRxObj = LocationDivisionRx();
LocationChildRx locationChildRxObj = LocationChildRx();
CheckoutRx checkoutRxObj = CheckoutRx();
WholesaleCartRx wholesaleCartRxObj = WholesaleCartRx();
WholesaleCheckoutRx wholesaleCheckoutRxObj = WholesaleCheckoutRx();

WholesaleOrderPaymentRx wholesaleOrderPaymentRxObj = WholesaleOrderPaymentRx();
CurrentUserRx currentUserRxObj = CurrentUserRx();

CatalogRx catalogRxObj = CatalogRx();
OnboardingRx onboardingRxObj = OnboardingRx();

LanguageLocaleRx languageLocaleRxObj = LanguageLocaleRx.instance;
ReferralsRx referralsRxObj = ReferralsRx.instance;
WithdrawalListRx withdrawalListRxObj = WithdrawalListRx.instance;
WithdrawalOptionsRx withdrawalOptionsRxObj = WithdrawalOptionsRx.instance;
BankRx bankRxObj = BankRx.instance;
BankBranchRx bankBranchRxObj = BankBranchRx.instance;
WalletBalanceRx walletBalanceRxObj = WalletBalanceRx.instance;
WalletTransactionRx walletTransactionRxObj = WalletTransactionRx.instance;
WalletTransactionDetailRx walletTransactionDetailRxObj = WalletTransactionDetailRx.instance;
WalletTopUpRx walletTopUpRxObj = WalletTopUpRx.instance;
RequestWithdrawalRx requestWithdrawalRxObj = RequestWithdrawalRx.instance;
TwoFactorChallengeRx twoFactorChallengeRxObj = TwoFactorChallengeRx.instance;
SubscriptionRx subscriptionRxObj = SubscriptionRx();
InvoiceRx invoiceRxObj = InvoiceRx.instance;
InvoiceDetailRx invoiceDetailRxObj = InvoiceDetailRx.instance;
ReceiptRx receiptRxObj = ReceiptRx.instance;
PartnerWebsiteRx partnerWebsiteRxObj = PartnerWebsiteRx.instance;
CustomerRx customerRxObj = CustomerRx.instance;
