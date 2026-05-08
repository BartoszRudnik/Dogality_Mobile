import 'dart:io';

import 'package:purchases_flutter/purchases_flutter.dart';

class PurchaseService {
  static const _apiKeyAndroid = 'goog_...';
  static const _apiKeyIOS = 'appl_xjeUadbjpefBxfOydVnNITrdZfU';

  Future<void> init() async {
    await Purchases.setLogLevel(LogLevel.debug);

    PurchasesConfiguration configuration;
    if (Platform.isAndroid) {
      configuration = PurchasesConfiguration(_apiKeyAndroid);
    } else {
      configuration = PurchasesConfiguration(_apiKeyIOS);
    }

    await Purchases.configure(configuration);
  }

  Future<void> logIn(String userId) async {
    await Purchases.logIn(userId);
  }

  Future<void> logOut() async {
    await Purchases.logOut();
  }

  Future<CustomerInfo> getCustomerInfo() async {
    final customerInfo = await Purchases.getCustomerInfo();

    return customerInfo;
  }

  Future<String> getAppUserId() async {
    return Purchases.appUserID;
  }

  Future<bool> get isPremium async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();

      return customerInfo.entitlements.all['premium']?.isActive ?? false;
    } on Exception catch (_) {
      return false;
    }
  }
}
