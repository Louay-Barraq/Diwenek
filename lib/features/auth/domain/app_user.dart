import 'package:flutter/foundation.dart';

@immutable
class AppUser {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final bool isAnonymous;

  /// Sign-in providers linked to the account, e.g. `google.com`, `password`.
  final List<String> providers;

  const AppUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    this.isAnonymous = false,
    this.providers = const [],
  });

  bool get usesGoogle => providers.contains('google.com');
  bool get usesPassword => providers.contains('password');

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.uid == uid &&
      other.email == email &&
      other.displayName == displayName &&
      other.photoUrl == photoUrl &&
      other.isAnonymous == isAnonymous &&
      listEquals(other.providers, providers);

  @override
  int get hashCode =>
      Object.hash(uid, email, displayName, photoUrl, isAnonymous, Object.hashAll(providers));
}
