import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/purchases_service.dart';

final purchasesServiceProvider = Provider<PurchasesService>((ref) => PurchasesService());

/// Whether the current user has an active Diwenek Pro entitlement.
final isProProvider = StreamProvider<bool>((ref) async* {
  final service = ref.watch(purchasesServiceProvider);
  yield service.isPro;
  yield* service.proChanges;
});
