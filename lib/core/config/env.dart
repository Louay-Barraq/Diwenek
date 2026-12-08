import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show appFlavor;

/// Build-time configuration, passed with
/// `flutter run --dart-define-from-file=config/env.json`.
abstract final class Env {
  static const revenueCatAndroidKey = String.fromEnvironment('REVENUECAT_ANDROID_KEY');
  static const revenueCatIosKey = String.fromEnvironment('REVENUECAT_IOS_KEY');

  /// RevenueCat entitlement identifier that unlocks Diwenek Pro.
  static const proEntitlement = 'pro';

  /// Pro features without a purchase: always on in the `dev` flavor, and in debug runs started with
  /// `--dart-define=DEBUG_PRO=true`. Never on in the `prod` (Play Store) flavor.
  static const _debugPro = bool.fromEnvironment('DEBUG_PRO');
  static bool get isDevFlavor => appFlavor == 'dev';
  static bool get debugPro => isDevFlavor || (kDebugMode && _debugPro && appFlavor != 'prod');

  static String get revenueCatKey {
    if (defaultTargetPlatform == TargetPlatform.iOS) return revenueCatIosKey;
    return revenueCatAndroidKey;
  }

  static bool get hasRevenueCat {
    final key = revenueCatKey;
    return key.isNotEmpty && !key.contains('xxxx');
  }
}
