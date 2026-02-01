import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diwenek/features/auth/domain/entities/user_entity.dart';
import 'package:diwenek/features/auth/domain/repositories/auth_repository.dart';
import 'package:diwenek/features/auth/data/repositories/firebase_auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository();
});

final authStateProvider = StreamProvider<UserEntity?>((ref) {
  return ref.watch(authRepositoryProvider).user;
});
