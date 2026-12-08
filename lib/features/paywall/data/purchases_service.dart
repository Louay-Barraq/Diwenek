import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/errors/app_exception.dart';

/// Thin wrapper around RevenueCat.
class PurchasesService {
  bool _configured = false;
  final _proController = StreamController<bool>.broadcast();
  bool _isPro = false;

  bool get isAvailable => Env.hasRevenueCat;
  bool get isPro => Env.debugPro || _isPro;
  Stream<bool> get proChanges => _proController.stream;

  Future<void> configure(String? appUserId) async {
    if (!isAvailable || _configured) return;
    try {
      if (kDebugMode) await Purchases.setLogLevel(LogLevel.info);
      final config = PurchasesConfiguration(Env.revenueCatKey)..appUserID = appUserId;
      await Purchases.configure(config);
      _configured = true;
      Purchases.addCustomerInfoUpdateListener(_onInfo);
      _onInfo(await Purchases.getCustomerInfo());
    } catch (e) {
      debugPrint('RevenueCat configure failed: $e');
    }
  }

  void _onInfo(CustomerInfo info) {
    _isPro = info.entitlements.active.containsKey(Env.proEntitlement);
    _proController.add(isPro);
  }

  /// Keeps RevenueCat's user in sync with the Firebase uid.
  Future<void> identify(String uid) async {
    if (!_configured) return configure(uid);
    try {
      final current = await Purchases.appUserID;
      if (current == uid) return;
      final result = await Purchases.logIn(uid);
      _onInfo(result.customerInfo);
    } catch (e) {
      debugPrint('RevenueCat logIn failed: $e');
    }
  }

  Future<Offering?> currentOffering() async {
    if (!_configured) return null;
    final offerings = await Purchases.getOfferings();
    return offerings.current;
  }

  /// Returns true if the purchase unlocked Pro, false if cancelled.
  Future<bool> purchase(Package package) async {
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _onInfo(result.customerInfo);
      return isPro;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) return false;
      if (code == PurchasesErrorCode.paymentPendingError) {
        throw const AppException('عملية الدفع قيد المعالجة. سيتم تفعيل الاشتراك فور اكتمالها.');
      }
      throw const AppException('تعذّر إتمام عملية الشراء. حاول مجدداً.');
    }
  }

  Future<bool> restore() async {
    if (!_configured) return false;
    try {
      _onInfo(await Purchases.restorePurchases());
      return isPro;
    } catch (_) {
      throw const AppException('تعذّر استعادة المشتريات. حاول مجدداً.');
    }
  }

  /// Opens the store's subscription management page, if available.
  Future<String?> managementUrl() async {
    if (!_configured) return null;
    final info = await Purchases.getCustomerInfo();
    return info.managementURL;
  }
}
