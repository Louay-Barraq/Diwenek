import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_repository.dart';
import '../../domain/app_user.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());

final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).userChanges;
});

/// The current user's uid, or null while signed out.
final currentUidProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider.select((s) => s.value?.uid));
});
