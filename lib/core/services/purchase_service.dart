import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class PurchaseService {
  static const _apiKeyAndroid = 'goog_...';
  static const _apiKeyIOS = 'appl_xjeUadbjpefBxfOydVnNITrdZfU';
  Future<void>? _initialization;
  bool _isInitialized = false;

  Future<void> init() {
    if (_isInitialized) return Future.value();

    final initialization = _initialization;
    if (initialization != null) return initialization;

    final nextInitialization = _configure();
    _initialization = nextInitialization;
    nextInitialization.whenComplete(() {
      if (identical(_initialization, nextInitialization)) {
        _initialization = null;
      }
    }).ignore();

    return nextInitialization;
  }

  Future<void> _configure() async {
    await Purchases.setLogLevel(kDebugMode ? LogLevel.debug : LogLevel.warn);

    PurchasesConfiguration configuration;
    if (Platform.isAndroid) {
      configuration = PurchasesConfiguration(_apiKeyAndroid);
    } else {
      configuration = PurchasesConfiguration(_apiKeyIOS);
    }

    await Purchases.configure(configuration);
    _isInitialized = true;
  }

  Future<void> logIn(String userId) async {
    await init();
    await Purchases.logIn(userId);
  }

  Future<void> logOut() async {
    await init();
    await Purchases.logOut();
  }

  Future<CustomerInfo> getCustomerInfo() async {
    await init();
    final customerInfo = await Purchases.getCustomerInfo();

    return customerInfo;
  }

  Future<bool> hasActiveSubscription() async {
    final customerInfo = await getCustomerInfo();

    return customerInfo.activeSubscriptions.isNotEmpty;
  }

  Future<String> getAppUserId() async {
    await init();
    return Purchases.appUserID;
  }

  Future<Offerings> getOfferings() async {
    await init();
    return Purchases.getOfferings();
  }

  Future<PurchaseResult> purchasePackage(Package package) async {
    await init();
    return Purchases.purchase(
      PurchaseParams.package(
        package,
      ),
    );
  }

  Future<CustomerInfo> restorePurchases() async {
    await init();
    return Purchases.restorePurchases();
  }

  Future<Offering?> getOfferingById(String offeringId) async {
    final offerings = await getOfferings();

    return offerings.getOffering(offeringId);
  }
}
