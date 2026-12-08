import 'package:flutter/foundation.dart';

/// Build-time configuration, passed with
/// `flutter run --dart-define-from-file=config/env.json`.
abstract final class Env {
  static const revenueCatAndroidKey = String.fromEnvironment('REVENUECAT_ANDROID_KEY');
  static const revenueCatIosKey = String.fromEnvironment('REVENUECAT_IOS_KEY');

  /// RevenueCat entitlement identifier that unlocks Diwenek Pro.
  static const proEntitlement = 'pro';

  /// Debug-only switch to preview Pro features without a purchase.
  static const _debugPro = bool.fromEnvironment('DEBUG_PRO');
  static bool get debugPro => kDebugMode && _debugPro;

  static String get revenueCatKey {
    if (defaultTargetPlatform == TargetPlatform.iOS) return revenueCatIosKey;
    return revenueCatAndroidKey;
  }

  static bool get hasRevenueCat {
    final key = revenueCatKey;
    return key.isNotEmpty && !key.contains('xxxx');
  }
}
