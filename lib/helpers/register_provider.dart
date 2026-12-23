import 'package:provider/provider.dart';

import '../providers/account_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/connectivity_provider.dart';
import '../providers/coupon_provider.dart';
import '../providers/change_pass_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/delete_account_provider.dart';
import '../providers/forgot_password_provider.dart';
import '../providers/invoice_provider.dart';
import '../providers/kyc_verification_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/packages_provider.dart';
import '../providers/profile_photo_provider.dart';
import '../providers/sign_up_provider.dart';
import '../providers/subscription_provider.dart';
import '../providers/supplier_dashboard_provider.dart';
import '../providers/supplier_register_provider.dart';
import '../providers/theme_provider.dart';
import 'toast.dart';

final providers = [
  ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
  ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
  ChangeNotifierProvider<ForgotPasswordProvider>(create: (_) => ForgotPasswordProvider()),
  ChangeNotifierProvider<SignUpProvider>(create: (_) => SignUpProvider()),
  ChangeNotifierProvider<SupplierRegisterProvider>(create: (_) => SupplierRegisterProvider()),
  ChangeNotifierProvider<DashboardProvider>(create: (_) => DashboardProvider()),
  ChangeNotifierProvider<InvoiceProvider>(create: (_) => InvoiceProvider()),
  ChangeNotifierProvider<SupplierDashboardProvider>(create: (_) => SupplierDashboardProvider()),
  ChangeNotifierProvider<AccountProvider>(create: (_) => AccountProvider()),
  ChangeNotifierProvider<ProfilePhotoProvider>(create: (_) => ProfilePhotoProvider()),
  ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider()),
  ChangeNotifierProvider<CouponProvider>(create: (_) => CouponProvider()),
  ChangeNotifierProvider<KycVerificationProvider>(create: (_) => KycVerificationProvider()),
  ChangeNotifierProvider<ChangePassProvider>(create: (_) => ChangePassProvider()),
  ChangeNotifierProvider<NotificationProvider>(create: (_) => NotificationProvider()),
  ChangeNotifierProvider<DeleteAccountProvider>(create: (_) => DeleteAccountProvider()),
  ChangeNotifierProvider<SubscriptionProvider>(create: (_) => SubscriptionProvider()),
  ChangeNotifierProvider<PackagesProvider>(create: (_) => PackagesProvider()),
  // Created at start (not lazily): a toast when the internet drops or returns.
  ChangeNotifierProvider<ConnectivityProvider>(
    create: (_) => ConnectivityProvider(
      onOffline: ToastUtil.showOfflineMessage,
      onOnline: ToastUtil.showOnlineMessage,
    ),
    lazy: false,
  ),
];
