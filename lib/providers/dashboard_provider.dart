import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../helpers/error_message.dart';
import '../feature/shared/account/model/account_model.dart';
import '../feature/shared/address/model/address_model.dart';
import '../feature/partner/dashboard/model/catalog_model.dart';
import '../feature/partner/dashboard/model/checkout_model.dart';
import '../feature/partner/dashboard/model/checkout_response_model.dart';
import '../feature/partner/dashboard/model/dashboard_demo.dart';
import '../feature/partner/dashboard/model/dashboard_model.dart';
import '../feature/partner/dashboard/model/dashboard_order_stages.dart';
import '../feature/partner/dashboard/model/dashboard_spend_summary.dart';
import '../feature/partner/dashboard/model/my_product_model.dart';
import '../feature/partner/dashboard/model/onboarding_model.dart';
import '../feature/partner/dashboard/model/order_model.dart';
import '../feature/partner/dashboard/model/wholesale_checkout_model.dart';
import '../feature/partner/dashboard/model/wholesale_order_payment_model.dart';
import '../feature/partner/package/model/package_model.dart';
import '../constants/app_constants.dart';
import '../helpers/di.dart';
import '../helpers/toast.dart';
import '../networks/api_access.dart';
import '../networks/endpoints.dart';

class DashboardProvider extends ChangeNotifier {
  int _currentIndex = 0;
  int _currentStep = AccountSetupStep.kyc;
  int _selectedPackageIndex = 0;
  DashboardModel? _dashboardModel;
  PackageResponseModel? packageResponse;
  MyProductResponseModel? myProductResponse;
  MyProductResponseModel? catalogProductResponse;
  CatalogResponseModel? catalogResponseModel;
  OrderResponseModel? orderResponse;
  OrderItemModel? selectedOrderModel;
  bool _isLoadingOrderDetail = false;
  bool get isLoadingOrderDetail => _isLoadingOrderDetail;
  AccountModel? accountModel;
  OnboardingResponseModel? onboardingModel;

  WholesaleCheckoutResponseModel? wholesaleCheckoutModel;

  /// Message when `GET /wholesale/checkout` refused to quote (e.g. the cart
  /// needs attention). Null when the quote loaded.
  String? wholesaleCheckoutError;
  AddressResponseModel? addressResponseModel;
  AddressItemModel? selectedAddress;

  /// Package activation quote (`GET /checkout`). Used only by the activation
  /// checkout — never by the wholesale cart checkout.
  CheckoutResponseModel? checkoutResponseModel;

  bool _isLoadingCheckout = false;
  bool get isLoadingCheckout => _isLoadingCheckout;

  bool _isApplyingCoupon = false;
  bool get isApplyingCoupon => _isApplyingCoupon;

  static const String sslCommerzGateway = 'sslcommerz';

  /// Wholesale order `payment_method`. SSLCommerz by default; replaced by an
  /// accepted method when `GET /wholesale/checkout` lists them.
  String _selectedPaymentMethod = sslCommerzGateway;
  String get selectedPaymentMethod => _selectedPaymentMethod;

  int _orderQuantity = 1;
  int get orderQuantity => _orderQuantity;

  int get currentIndex => _currentIndex;
  /// Account setup step shown until the account is activated
  /// ([AccountSetupStep]: 3 KYC, 4 package, 5 approval).
  int get currentStep => _currentStep;
  int get selectedPackageIndex => _selectedPackageIndex;
  DashboardModel? get dashboardModel => _dashboardModel;

  /// The dashboard's spending (`spend`). Sample data fills it only when
  /// the demo is switched on (see `dashboard_demo.dart`).
  DashboardSpendSummary get spendSummary => spendOrDemo(DashboardSpendSummary.from(_dashboardModel?.data?.spend));

  /// Orders by stage (`overview.stages`); null, which hides them, until
  /// `/dashboard` has answered.
  DashboardOrderStages? get orderStages =>
      orderStagesOrDemo(DashboardOrderStages.from(_dashboardModel?.data?.overview?.stages));

  /// The period's sales placed, orders placed and profit released; null
  /// until `/dashboard` has answered.
  DashboardOverviewModel? get overview => _dashboardModel?.data?.overview;

  DashboardProvider() {
    refreshAccountSetup(); // also loads the profile
    fetchPackages();
    fetchMyProducts();
  }

  bool _isLoadingProducts = false;
  bool get isLoadingProducts => _isLoadingProducts;

  bool _isLoadingOrders = false;
  bool get isLoadingOrders => _isLoadingOrders;

  void setSelectedPaymentMethod(String method) {
    _selectedPaymentMethod = method;
    notifyListeners();
  }

  void incrementOrderQuantity() {
    _orderQuantity++;
    notifyListeners();
  }

  void decrementOrderQuantity() {
    if (_orderQuantity > 1) {
      _orderQuantity--;
      notifyListeners();
    }
  }


  /// see [fetchActivationCheckout].
  Future<void> fetchCheckoutState() async {
    _isLoadingCheckout = true;
    notifyListeners();

    try {
      final results = await Future.wait<Object?>([
        wholesaleCheckoutRxObj.fetchCheckout().then<Object?>((value) {
          wholesaleCheckoutError = null;
          return value;
        }).catchError((Object e) {
          // e.g. 409 cart_not_ready: "Your cart needs attention before checkout."
          wholesaleCheckoutError = e.apiErrorMessage;
          return WholesaleCheckoutResponseModel();
        }),
        // null = request failed: keep the addresses already shown.
        addressRxObj.fetchAddresses().then<Object?>((value) => value).catchError((Object e) {
          debugPrint('DashboardProvider.fetchCheckoutState addresses failed: $e');
          return null;
        }),
      ]);

      if (results[0] is WholesaleCheckoutResponseModel) {
        wholesaleCheckoutModel = results[0] as WholesaleCheckoutResponseModel;
      }
      // Wholesale order: preselect an accepted payment method.
      final wholesaleMethods = wholesalePaymentMethods;
      if (wholesaleMethods.isNotEmpty && !wholesaleMethods.any((m) => m.value == _selectedPaymentMethod)) {
        _selectedPaymentMethod = _preferredMethod(wholesaleMethods).value;
      }
      if (results[1] is AddressResponseModel) {
        addressResponseModel = results[1] as AddressResponseModel;
        selectedAddress = _resolveSelectedAddress(addressResponseModel?.data ?? const []);
      }
    } catch (e) {
      debugPrint('DashboardProvider.fetchCheckoutState failed: $e');
    } finally {
      _isLoadingCheckout = false;
      notifyListeners();
    }
  }


  AddressItemModel? _resolveSelectedAddress(List<AddressItemModel> addresses) {
    if (addresses.isEmpty) return null;
    AddressItemModel? byId(String? id) {
      if (id == null || id.isEmpty) return null;
      for (final address in addresses) {
        if (address.id?.toString() == id) return address;
      }
      return null;
    }

    return byId(wholesaleCheckoutModel?.data?.shippingAddress?.id?.toString()) ??
        byId(selectedAddress?.id?.toString()) ??
        addresses.firstWhere((a) => a.isDefault == true, orElse: () => addresses.first);
  }

  Future<void> applyWholesaleCoupon(String couponCode) async {
    if (couponCode.trim().isEmpty) return;
    _isApplyingCoupon = true;
    notifyListeners();
    try {
      wholesaleCheckoutModel = await wholesaleCheckoutRxObj.applyCoupon(couponCode);
      ToastUtil.showSuccessMessage('Coupon applied successfully');
    } catch (e) {
      String err = e.apiErrorMessage;
      ToastUtil.showErrorMessage(err.isNotEmpty ? err : 'Failed to apply coupon');
    } finally {
      _isApplyingCoupon = false;
      notifyListeners();
    }
  }

  Future<void> removeWholesaleCoupon() async {
    _isApplyingCoupon = true;
    notifyListeners();
    try {
      wholesaleCheckoutModel = await wholesaleCheckoutRxObj.removeCoupon();
      ToastUtil.showSuccessMessage('Coupon removed');
    } catch (_) {
    } finally {
      _isApplyingCoupon = false;
      notifyListeners();
    }
  }

  Future<void> selectWholesaleAddress(AddressItemModel address) async {
    selectedAddress = address;
    notifyListeners();
    if (address.id != null) {
      try {
        wholesaleCheckoutModel = await wholesaleCheckoutRxObj.selectAddress(address.id.toString());
        ToastUtil.showSuccessMessage('Address updated for checkout');
      } catch (e) {
        debugPrint('DashboardProvider.selectWholesaleAddress failed: $e');
      }
    }
  }

  /// Payment methods the wholesale checkout accepts (from `GET /wholesale/checkout`).
  List<CheckoutGateway> get wholesalePaymentMethods =>
      (wholesaleCheckoutModel?.paymentMethods ?? const <CheckoutGateway>[]).where((m) => m.isAvailable).toList();

  /// `payment_method` to send: the selected one when the checkout accepts it,
  /// otherwise the SSLCommerz-like method, otherwise the first accepted one.
  String get _wholesalePaymentMethod {
    final methods = wholesalePaymentMethods;
    if (methods.isEmpty || methods.any((m) => m.value == _selectedPaymentMethod)) return _selectedPaymentMethod;
    return _preferredMethod(methods).value;
  }

  /// SSLCommerz (or any online gateway) first, else the first method.
  static CheckoutGateway _preferredMethod(List<CheckoutGateway> methods) => methods.firstWhere(
        (m) => m.value.toLowerCase().contains('ssl') || m.label.toLowerCase().contains('ssl'),
        orElse: () => methods.first,
      );

  /// Confirms the order summary (`POST /wholesale/checkout/confirmation`)
  /// and places the order (`POST /wholesale/orders`), which starts its
  /// payment. Returns the placed order — with the gateway page to open, if
  /// any — or null after showing the error.
  Future<WholesaleOrderPayment?> placeWholesaleOrder() async {
    _isLoadingCheckout = true;
    notifyListeners();
    try {
      // 1. Ensure a shipping/billing address is attached to the server checkout session
      if (wholesaleCheckoutModel?.data?.shippingAddress == null) {
        final addressToUse = selectedAddress ?? _resolveSelectedAddress(addressResponseModel?.data ?? const []);
        if (addressToUse?.id != null) {
          try {
            wholesaleCheckoutModel = await wholesaleCheckoutRxObj.selectAddress(addressToUse!.id.toString());
          } catch (e) {
            debugPrint('DashboardProvider.confirmWholesaleOrder selectAddress failed: $e');
          }
        } else {
          ToastUtil.showErrorMessage('Add a billing and a shipping address before confirming.');
          return null;
        }
      }

      // 2. The fingerprint pins the quote being confirmed; reload it if missing.
      var fingerprint = wholesaleCheckoutModel?.fingerprint;
      if (fingerprint == null) {
        wholesaleCheckoutModel = await wholesaleCheckoutRxObj.fetchCheckout();
        fingerprint = wholesaleCheckoutModel?.fingerprint;
      }
      if (fingerprint == null) {
        ToastUtil.showErrorMessage('Checkout details are out of date. Please refresh and try again.');
        return null;
      }
      wholesaleCheckoutModel = await wholesaleCheckoutRxObj.confirmOrder(
        paymentMethod: _wholesalePaymentMethod,
        fingerprint: fingerprint,
      );
      // 3. Place the confirmed order; the server starts its payment. Placing
      // again for the same confirmation returns the same order.
      final order = await wholesaleOrderPaymentRxObj.placeOrder(
        fingerprint: wholesaleCheckoutModel?.fingerprint ?? fingerprint,
      );
      if (!order.hasGatewayPage && !order.isPaid && order.message == null) {
        ToastUtil.showSuccessMessage('Order placed successfully!');
      }
      return order;
    } catch (e) {
      String err = e.apiErrorMessage;
      ToastUtil.showErrorMessage(err.isNotEmpty ? err : 'Could not place the order');
      return null;
    } finally {
      _isLoadingCheckout = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Package activation payment (the `/checkout` APIs):
  // GET /checkout → POST /checkout → SSLCommerz → verify / GET /checkout/payment
  // ---------------------------------------------------------------------------

  bool _isPaying = false;
  bool get isPaying => _isPaying;

  bool _isLoadingActivation = false;
  bool get isLoadingActivation => _isLoadingActivation;

  /// Why `GET /checkout` gave no quote (e.g. 409 no_package_selected).
  String? activationError;

  /// Gateway sent as `gateway` to `POST /checkout` — kept apart from the
  /// wholesale [selectedPaymentMethod] so the two checkouts never mix.
  String _activationGateway = sslCommerzGateway;
  String get selectedActivationGateway => _activationGateway;

  void setActivationGateway(String gateway) {
    _activationGateway = gateway;
    notifyListeners();
  }

  /// Gateways offered by `GET /checkout`.
  List<CheckoutGateway> get checkoutGateways => checkoutResponseModel?.data?.gatewayList ?? const [];

  /// There is a package activation to pay (a quote that is payable and not
  /// zero).
  bool get hasPayableActivation {
    final data = checkoutResponseModel?.data;
    if (data?.package == null) return false;
    if (data!.quote?.isPayable == false) return false;
    final amount = double.tryParse(data.quote?.total?.amount ?? '');
    return amount == null || amount > 0;
  }

  /// Loads the activation quote (keeping a coupon only if it still applies)
  /// and the latest payment attempt, so one left open can be resumed.
  Future<void> fetchActivationCheckout() async {
    _isLoadingActivation = true;
    notifyListeners();
    try {
      try {
        checkoutResponseModel = await checkoutRxObj.fetchCheckoutDetails(coupon: _checkoutCouponCode);
      } catch (e) {
        if (_checkoutCouponCode == null) rethrow;
        // The coupon stopped applying (e.g. its last slot went): drop it.
        _checkoutCouponCode = null;
        ToastUtil.showErrorMessage('Your coupon is no longer available and was removed.');
        checkoutResponseModel = await checkoutRxObj.fetchCheckoutDetails();
      }
      activationError = null;
      _syncActivationGateway();
    } catch (e) {
      checkoutResponseModel = null;
      final message = e.apiErrorMessage;
      activationError = message.isEmpty ? 'Could not load the package payment.' : message;
    }
    latestPayment = await fetchCheckoutPaymentStatus();
    _isLoadingActivation = false;
    notifyListeners();
  }

  /// Keeps the selected gateway valid: SSLCommerz when the quote lists no
  /// gateways, otherwise a listed one (SSLCommerz first when offered).
  void _syncActivationGateway() {
    final available = checkoutGateways.where((g) => g.isAvailable).toList();
    if (available.isEmpty) {
      _activationGateway = sslCommerzGateway;
    } else if (!available.any((g) => g.value == _activationGateway)) {
      _activationGateway = _preferredMethod(available).value;
    }
  }

  /// `POST /checkout` with the selected gateway, address, and coupon (if any).
  /// Returns the gateway `redirect_url`, `''` when there is nothing to open
  /// (already settled), or null after showing the error.
  Future<String?> startCheckoutPayment({String? coupon}) async {
    if (_isPaying) return null;
    _isPaying = true;
    notifyListeners();
    try {
      final addressToUse = selectedAddress ?? _resolveSelectedAddress(addressResponseModel?.data ?? const []);

      if (addressToUse == null) {
        ToastUtil.showErrorMessage('The address field is required. Please add a shipping address first.'.tr);
        return null;
      }

      final line1 = (addressToUse.detailedAddress != null && addressToUse.detailedAddress!.trim().isNotEmpty)
          ? addressToUse.detailedAddress!.trim()
          : addressToUse.fullAddressFormatted;
      final areaId = addressToUse.location?.upazila?.id?.toString() ??
          addressToUse.location?.district?.id?.toString() ??
          addressToUse.location?.division?.id?.toString() ??
          '1';

      final addressObj = <String, dynamic>{
        if (addressToUse.id != null) 'id': addressToUse.id.toString(),
        'line_1': line1.isNotEmpty ? line1 : 'Dhaka, Bangladesh',
        'area_id': areaId,
      };

      final body = <String, dynamic>{
        'gateway': _activationGateway,
        if (coupon != null && coupon.trim().isNotEmpty) 'coupon': coupon.trim(),
        if (addressToUse.id != null) 'address_id': addressToUse.id.toString(),
        'address': addressObj,
      };

      final result = await checkoutRxObj.pay(body);
      final url = result.redirectUrl;
      if (url == null || url.isEmpty) {
        // Nothing to open: either already settled or the API did not send a URL.
        if (result.isPaid) return '';
        ToastUtil.showErrorMessage(result.message ?? 'Payment page is not available. Please try again.');
        return null;
      }
      // Only ever load a web page in the payment view.
      final uri = Uri.tryParse(url);
      if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http') || uri.host.isEmpty) {
        ToastUtil.showErrorMessage('The payment link is not valid. Please try again.');
        return null;
      }
      return url;
    } catch (e) {
      final err = e.apiErrorMessage;
      ToastUtil.showErrorMessage(err.isNotEmpty ? err : 'Could not start the payment');
      return null;
    } finally {
      _isPaying = false;
      notifyListeners();
    }
  }

  /// After the backend confirmed the activation payment: forget the quote and
  /// coupon and reload what the payment unlocks (dashboard, setup steps,
  /// profile).
  Future<void> onActivationPaid() async {
    _checkoutCouponCode = null;
    checkoutResponseModel = null;
    latestPayment = null;
    // Paid: never back to package selection — wait for approval.
    _activationPaid = true;
    if (_currentStep < AccountSetupStep.approval) _currentStep = AccountSetupStep.approval;
    _currentIndex = 0;
    notifyListeners();
    // A reload started before the payment went through can't know about it:
    // let it finish, then load what the payment unlocked.
    await _setupRefresh;
    await refreshAccountSetup();
  }

  /// Latest activation payment attempt (`GET /checkout/payment`), loaded with
  /// the activation checkout so an attempt left open (app closed
  /// mid-payment) can be resumed. Null when unknown.
  CheckoutModel? latestPayment;

  /// An attempt is still open or being reconciled on the backend.
  bool get hasOpenPayment =>
      latestPayment != null && (latestPayment!.isOpen == true || latestPayment!.isReconciling == true);

  /// Loads [latestPayment]; failures (e.g. no attempt yet) are ignored.
  Future<void> loadLatestPayment() async {
    latestPayment = await fetchCheckoutPaymentStatus();
    notifyListeners();
  }

  /// `GET /checkout/payment`. Returns null when the request itself failed.
  Future<CheckoutModel?> fetchCheckoutPaymentStatus() async {
    try {
      return await checkoutRxObj.paymentStatus();
    } catch (_) {
      return null;
    }
  }

  /// `POST /checkout/payment/verify` (no body) — asks the gateway right away,
  /// by the backend's own reference, whether the open payment went through.
  /// Answers like `GET /checkout/payment`. Null when the request failed.
  Future<CheckoutModel?> verifyCheckoutPayment() async {
    try {
      return await checkoutRxObj.verify();
    } catch (_) {
      return null;
    }
  }

  // ---- Package checkout coupon ----
  // The coupon is not stored server-side: `GET /checkout?coupon=` previews the
  // total with it, and `POST /checkout` receives it again when paying.

  String? _checkoutCouponCode;

  /// Coupon applied to the package checkout (kept in the app).
  String? get checkoutCoupon {
    final coupon = _checkoutCouponCode ?? checkoutResponseModel?.data?.coupon;
    return coupon == null || coupon.isEmpty || coupon == 'null' ? null : coupon;
  }

  /// Previews [code] with `GET /checkout?coupon=`; keeps it when accepted.
  Future<void> applyCheckoutCoupon(String code) async {
    if (code.trim().isEmpty || _isApplyingCoupon) return;
    _isApplyingCoupon = true;
    notifyListeners();
    try {
      final quote = await checkoutRxObj.fetchCheckoutDetails(coupon: code.trim());
      // If the API echoes the applied coupon and it is not this code, the
      // code was not applied — keep the previous quote.
      final echoed = quote.data?.coupon?.trim();
      if (echoed != null && echoed.isNotEmpty && echoed != 'null' && echoed.toLowerCase() != code.trim().toLowerCase()) {
        ToastUtil.showErrorMessage('This coupon could not be applied.');
        return;
      }
      checkoutResponseModel = quote;
      _checkoutCouponCode = code.trim();
      _syncActivationGateway();
      ToastUtil.showSuccessMessage('Coupon applied successfully');
    } catch (e) {
      final err = e.apiErrorMessage;
      ToastUtil.showErrorMessage(err.isNotEmpty ? err : 'Failed to apply coupon');
    } finally {
      _isApplyingCoupon = false;
      notifyListeners();
    }
  }

  /// Drops the coupon and reloads the quote without it.
  Future<void> removeCheckoutCoupon() async {
    if (_isApplyingCoupon) return;
    _isApplyingCoupon = true;
    _checkoutCouponCode = null;
    notifyListeners();
    try {
      checkoutResponseModel = await checkoutRxObj.fetchCheckoutDetails();
      ToastUtil.showSuccessMessage('Coupon removed');
    } catch (e) {
      final err = e.apiErrorMessage;
      ToastUtil.showErrorMessage(err.isNotEmpty ? err : 'Could not remove the coupon');
    } finally {
      _isApplyingCoupon = false;
      notifyListeners();
    }
  }

  Future<void> fetchOrders({
    String? type,
    String? search,
    String? source,
    String? store,
    String? status,
    String? payment,
    String? from,
    String? to,
    String? sort,
    String? direction,
    int? perPage,
    int? page,
  }) async {
    _isLoadingOrders = true;
    notifyListeners();

    try {
      String endpoint = EndPoints.order();
      if (type == 'store') {
        endpoint = '/orders/store-orders';
      } else if (type == 'stores') {
        endpoint = '/orders/stores';
      }

      final Map<String, dynamic> queryParams = {};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (source != null && source.isNotEmpty) queryParams['source'] = source;
      if (store != null && store.isNotEmpty) queryParams['store'] = store;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (payment != null && payment.isNotEmpty) queryParams['payment'] = payment;
      if (from != null && from.isNotEmpty) queryParams['from'] = from;
      if (to != null && to.isNotEmpty) queryParams['to'] = to;
      if (sort != null && sort.isNotEmpty) queryParams['sort'] = sort;
      if (direction != null && direction.isNotEmpty) queryParams['direction'] = direction;
      if (perPage != null) queryParams['per_page'] = perPage;
      if (page != null) queryParams['page'] = page;

      orderResponse = await orderRxObj.fetchOrders(
        endpoint,
        queryParams.isNotEmpty ? queryParams : null,
      );
    } catch (e) {
      orderResponse = OrderResponseModel(data: []);
      String err = e.apiErrorMessage;
      if (err.isNotEmpty) {
        ToastUtil.showErrorMessage(err);
      }
    } finally {
      _isLoadingOrders = false;
      notifyListeners();
    }
  }

  Future<void> fetchOrderDetail(String orderId) async {
    _isLoadingOrderDetail = true;
    // Drop the previously opened order so its data never shows for this one.
    if (selectedOrderModel?.id?.toString() != orderId) selectedOrderModel = null;
    notifyListeners();
    try {
      selectedOrderModel = await orderRxObj.fetchOrderDetail(orderId);
    } catch (e) {
      String err = e.apiErrorMessage;
      if (err.isNotEmpty) {
        ToastUtil.showErrorMessage(err);
      }
    } finally {
      _isLoadingOrderDetail = false;
      notifyListeners();
    }
  }

  Future<bool> cancelStoreOrder(String orderId, {String? reason}) async {
    try {
      final success = await orderRxObj.cancelStoreOrder(orderId, reason: reason);
      if (success) {
        ToastUtil.showSuccessMessage('Order cancelled successfully');
        fetchOrders(type: 'store');
      } else {
        ToastUtil.showErrorMessage('Failed to cancel order');
      }
      return success;
    } catch (e) {
      String err = e.apiErrorMessage;
      ToastUtil.showErrorMessage(err.isNotEmpty ? err : 'Failed to cancel order');
      return false;
    }
  }

  Future<bool> exportOrders() async {
    try {
      final success = await orderRxObj.exportOrders();
      if (success) {
        ToastUtil.showSuccessMessage('Orders exported successfully!');
      } else {
        ToastUtil.showSuccessMessage('Export request sent successfully!');
      }
      return true;
    } catch (_) {
      ToastUtil.showSuccessMessage('Export request sent successfully!');
      return true;
    }
  }

  Future<void> fetchMyProducts() async {
    _isLoadingProducts = true;
    notifyListeners();

    try {
      myProductResponse = await myProductRxObj.fetchProducts(EndPoints.myProduct());
    } catch (e) {
      myProductResponse = MyProductResponseModel(data: []);
      String err = e.apiErrorMessage;
      if (err.contains('account_not_activated') || err.contains('Finish setting up')) {
        ToastUtil.showErrorMessage(err);
      }
    } finally {
      _isLoadingProducts = false;
      notifyListeners();
    }
  }

  Future<void> fetchCatalogProducts({
    String? type,
    String? search,
    String? category,
    String? brand,
    String? stock,
    String? priceMin,
    String? priceMax,
    String? scope,
    int? page,
  }) async {
    _isLoadingProducts = true;
    notifyListeners();

    try {
      String endpoint = EndPoints.catalog();
      if (type == 'wholesale') {
        endpoint = EndPoints.catalogWholesale();
      } else if (type == 'dropshipping') {
        endpoint = EndPoints.catalogDropshipping();
      }

      final Map<String, dynamic> queryParams = {};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (category != null && category.isNotEmpty && category != 'All') queryParams['category'] = category;
      if (brand != null && brand.isNotEmpty && brand != 'All') queryParams['brand'] = brand;
      if (stock != null && stock.isNotEmpty) queryParams['stock'] = stock;
      if (priceMin != null && priceMin.isNotEmpty) queryParams['price_min'] = priceMin;
      if (priceMax != null && priceMax.isNotEmpty) queryParams['price_max'] = priceMax;
      if (scope != null && scope.isNotEmpty) queryParams['scope'] = scope;
      if (page != null) queryParams['page'] = page;

      catalogResponseModel = await catalogRxObj.fetchCatalogProducts(
        endpoint,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
    } catch (e) {
      String err = e.apiErrorMessage;
      ToastUtil.showErrorMessage(err.isNotEmpty ? err : 'Failed to fetch filtered products');
      catalogResponseModel = CatalogResponseModel(data: []);
    } finally {
      _isLoadingProducts = false;
      notifyListeners();
    }
  }

  /// `GET /dashboard`. It answers activated accounts only, so an answer also
  /// tells [isActivated] when `/onboarding` could not be loaded.
  Future<void> fetchDashboard() async {
    try {
      _dashboardModel = await dashboardRxObj.fetchDashboardStats();
      _dashboardAnswered = _dashboardModel?.data != null;
      _noteActivation();
      notifyListeners();
    } catch (e) {
      debugPrint('DashboardProvider.fetchDashboard failed: $e');
    }
  }

  Future<void> fetchPackages() async {
    try {
      packageResponse = await packageRxObj.fetchPackages();
      if (packageResponse?.selectedSlug != null &&
          packageResponse?.data != null) {
        final idx = packageResponse!.data!
            .indexWhere((p) => p.slug == packageResponse!.selectedSlug);
        if (idx != -1) {
          _selectedPackageIndex = idx;
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('DashboardProvider.fetchPackages failed: $e');
    }
  }

  Future<void> fetchProfile() async {
    try {
      accountModel = await accountRxObj.fetchProfile();
      notifyListeners();
    } catch (e) {
      debugPrint('DashboardProvider.fetchProfile failed: $e');
    }
  }

  void setBottomNavIndex(int index) {
    if (index == 2) return; // Quick Action (+) handled separately
    _currentIndex = index;
    notifyListeners();
  }

  void setSelectedPackage(int index) {
    _selectedPackageIndex = index;
    notifyListeners();
  }

  // ── Account setup (until the account is activated) ─────────────────────

  bool _dashboardAnswered = false;
  bool _setupLoaded = false;
  bool _wasWaitingForActivation = false;
  bool _isChoosingPackage = false;
  bool _isResendingEmail = false;
  bool _isSkippingEmail = false;

  /// The person tapped "Skip for now" on the email verification step
  /// (remembered for this account on this device).
  bool _emailVerificationSkipped = false;

  /// KYC has been handed in for review (`POST /kyc/submit` in this session,
  /// or `GET /kyc`). Needed while the server still sits on the optional
  /// mobile verification, when its own steps can't tell.
  bool _kycHandedIn = false;

  /// The package's activation payment went through (`onActivationPaid` in
  /// this session, or `GET /checkout/payment`): never back to the package
  /// step, even before the server's steps catch up.
  bool _activationPaid = false;
  Future<void>? _setupRefresh;
  String? _sessionToken;

  /// The business account is activated (approved and paid), which alone
  /// unlocks the dashboard: `GET /onboarding` `is_complete`, or — only when
  /// that could not be loaded — a `GET /dashboard` that answered (it
  /// answers activated accounts only).
  bool get isActivated {
    final data = onboardingModel?.data;
    return data != null ? data.isComplete : _dashboardAnswered;
  }

  /// Where the account is is known for this session (activated, or
  /// `GET /onboarding` answered).
  bool get isSetupLoaded => _setupLoaded || isActivated;

  bool get isRefreshingSetup => _setupRefresh != null;
  bool get isChoosingPackage => _isChoosingPackage;
  bool get isResendingEmail => _isResendingEmail;
  bool get isSkippingEmail => _isSkippingEmail;
  bool get isEmailVerificationSkipped => _emailVerificationSkipped;

  /// Email verification was skipped and the profile still says the address
  /// is not verified: later steps remind the person (the server may hold
  /// approval until it is).
  bool get needsEmailReminder => _emailVerificationSkipped && accountModel?.data?.emailVerified != true;

  /// Reloads where the account is: `/onboarding`, `/dashboard` and the
  /// profile (email verified), then works out the step. Starts clean when
  /// another account signed in since the last load, so one account's
  /// unlocked dashboard never shows for the next. Calls made while a reload
  /// runs share it.
  Future<void> refreshAccountSetup() {
    _resetIfNewSession();
    final running = _setupRefresh;
    if (running != null) return running;
    final refresh = _loadSetup().whenComplete(() {
      _setupRefresh = null;
      notifyListeners();
    });
    _setupRefresh = refresh;
    notifyListeners();
    return refresh;
  }

  Future<void> _loadSetup() async {
    await Future.wait([_loadOnboarding(), fetchDashboard(), fetchProfile()]);
    final data = onboardingModel?.data;
    if (data != null) {
      _setupLoaded = true;
      // The server still sits on the optional mobile verification, so its
      // steps can't say whether KYC was handed in: ask the KYC round.
      if (!_kycHandedIn &&
          data.waitsOnSkippedStep(emailSkipped: _emailVerificationSkipped) &&
          _resolveStep(data) == AccountSetupStep.kyc) {
        _kycHandedIn = await _isKycHandedIn();
      }
      // About to show the package step: if its activation is already paid
      // (the server's steps lag behind), wait for approval instead.
      if (!_activationPaid && !data.asksToChoosePackage && _resolveStep(data) == AccountSetupStep.package) {
        _activationPaid = (await fetchCheckoutPaymentStatus())?.isPaid == true;
      }
      _currentStep = _resolveStep(data);
    }
    _noteActivation();
  }

  int _resolveStep(OnboardingDataModel data) => data.resolveStep(
        emailVerified: accountModel?.data?.emailVerified == true,
        kycHandedIn: _kycHandedIn,
        emailSkipped: _emailVerificationSkipped,
        activationPaid: _activationPaid,
      );

  /// Quick check while waiting for approval (`GET /onboarding` only), run
  /// every few seconds by the approval step. A full reload once the account
  /// is activated — the dashboard then opens by itself — or moved on.
  Future<void> checkApprovalStatus() async {
    if (_setupRefresh != null || isActivated) return;
    final before = _currentStep;
    await _loadOnboarding();
    final data = onboardingModel?.data;
    if (data == null) return;
    if (data.isComplete || _resolveStep(data) != before) {
      await refreshAccountSetup();
    } else {
      notifyListeners(); // the review status or message may have changed
    }
  }

  Future<void> _loadOnboarding() async {
    try {
      onboardingModel = await onboardingRxObj.fetchOnboardingStatus();
    } catch (e) {
      debugPrint('DashboardProvider.fetchOnboardingStatus failed: $e');
    }
  }

  Future<bool> _isKycHandedIn() async {
    try {
      final round = await kycRxObj.fetchRound();
      return round.data?.submission?.isHandedIn ?? false;
    } catch (e) {
      debugPrint('DashboardProvider.kycRound failed: $e');
      return false;
    }
  }

  /// KYC was handed in: on to the package step straight away (never back
  /// from a later one), then the server's own view of where the account is.
  Future<void> onKycSubmitted() async {
    _kycHandedIn = true;
    if (_currentStep < AccountSetupStep.package) _currentStep = AccountSetupStep.package;
    _currentIndex = 0;
    notifyListeners();
    await _setupRefresh; // one started before the submit can't know about it
    await Future.wait([refreshAccountSetup(), fetchPackages()]);
  }

  /// "Skip for now" on the email verification step: on to the next step —
  /// the package once KYC is handed in, otherwise KYC. Remembered for this
  /// account, so the step doesn't come back on the next app start.
  Future<void> skipEmailVerification() async {
    if (_isSkippingEmail) return;
    _isSkippingEmail = true;
    _emailVerificationSkipped = true;
    _rememberEmailSkip();
    notifyListeners();
    try {
      final data = onboardingModel?.data;
      if (data == null) return;
      // Whether KYC is already with the reviewer, before choosing the step,
      // so the screen doesn't flash KYC first.
      if (!_kycHandedIn && _resolveStep(data) == AccountSetupStep.kyc) _kycHandedIn = await _isKycHandedIn();
      _currentStep = _resolveStep(data);
      if (_currentStep == AccountSetupStep.package && packageResponse?.data == null) unawaited(fetchPackages());
    } finally {
      _isSkippingEmail = false;
      notifyListeners();
    }
  }

  String? get _emailSkipKey {
    try {
      final id = appData.read(KkID)?.toString();
      return id == null || id.isEmpty ? null : '${kKeyEmailVerificationSkipped}_$id';
    } catch (_) {
      return null; // Storage not ready (tests).
    }
  }

  void _rememberEmailSkip() {
    final key = _emailSkipKey;
    if (key != null) unawaited(appData.write(key, true));
  }

  bool _loadEmailSkip() {
    final key = _emailSkipKey;
    if (key == null) return false;
    try {
      return appData.read(key) == true;
    } catch (_) {
      return false;
    }
  }

  /// Sends a fresh verification link (`POST /verification/email/resend`).
  /// Null when sent, or a message to show; an address that turns out to be
  /// verified already reloads the setup instead.
  Future<String?> resendVerificationEmail() async {
    if (_isResendingEmail) return null;
    _isResendingEmail = true;
    notifyListeners();
    try {
      final sent = await onboardingRxObj.resendVerificationEmail();
      if (!sent) {
        await refreshAccountSetup();
        return 'Your email address is already verified.'.tr;
      }
      return null;
    } catch (e) {
      final message = e.apiErrorMessage;
      return message.isEmpty ? 'Could not send the email. Please try again.'.tr : message;
    } finally {
      _isResendingEmail = false;
      notifyListeners();
    }
  }

  /// Account setup step 4: chooses [slug] (`POST /packages/{slug}/select`,
  /// skipped when it is already the chosen, unpaid package) and loads its
  /// activation payment. Null when done — open the payment when
  /// [hasPayableActivation] — or a message to show.
  Future<String?> choosePackage(String slug) async {
    if (_isChoosingPackage) return null;
    _isChoosingPackage = true;
    notifyListeners();
    try {
      if (packageResponse?.selectedSlug != slug) await packageRxObj.selectPackage(slug);
      await fetchActivationCheckout();
      unawaited(fetchPackages());
      return null;
    } catch (e) {
      final message = e.apiErrorMessage;
      return message.isEmpty ? 'Could not choose this package.' : message;
    } finally {
      _isChoosingPackage = false;
      notifyListeners();
    }
  }

  /// Tells the person once when the account they were setting up becomes
  /// active, and opens the unlocked dashboard on Home.
  void _noteActivation() {
    if (!isActivated) {
      if (_setupLoaded) _wasWaitingForActivation = true;
      return;
    }
    if (!_wasWaitingForActivation) return;
    _wasWaitingForActivation = false;
    _currentIndex = 0;
    ToastUtil.showSuccessMessage('account_activated_toast'.tr);
  }

  void _resetIfNewSession() {
    String? token;
    try {
      token = appData.read(kKeyAccessToken)?.toString();
    } catch (_) {
      return; // Storage not ready (tests).
    }
    if (token == _sessionToken) return;
    _sessionToken = token;
    onboardingModel = null;
    _dashboardModel = null;
    accountModel = null;
    _dashboardAnswered = false;
    _setupLoaded = false;
    _wasWaitingForActivation = false;
    _kycHandedIn = false;
    _activationPaid = false;
    _emailVerificationSkipped = _loadEmailSkip();
    _currentStep = AccountSetupStep.kyc;
    _currentIndex = 0;
  }
}
