import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_limits.dart';
import '../../../core/errors/app_exception.dart';

/// Tracks free-tier AI usage per day in `users/{uid}/meta/usage`.
///
/// Security rules only allow this counter to move forward, so a client can't
/// reset its own usage within a day.
class UsageQuotaService {
  UsageQuotaService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static String today() => DateFormat('yyyy-MM-dd').format(DateTime.now().toUtc());

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid).collection('meta').doc('usage');

  Stream<int> watchRemaining(String uid) {
    return _doc(uid).snapshots().map((s) => remainingFrom(s.data()));
  }

  static int remainingFrom(Map<String, dynamic>? data) {
    if (data == null || data['day'] != today()) return AppLimits.freeDailyExtractions;
    final used = (data['count'] as num?)?.toInt() ?? 0;
    return (AppLimits.freeDailyExtractions - used).clamp(0, AppLimits.freeDailyExtractions);
  }

  /// Reserves one extraction. Throws [QuotaExceededException] when used up.
  Future<void> consume(String uid) async {
    await _db.runTransaction((tx) async {
      final snap = await tx.get(_doc(uid));
      final data = snap.data();
      final day = today();
      final sameDay = data != null && data['day'] == day;
      final used = sameDay ? (data['count'] as num?)?.toInt() ?? 0 : 0;
      final refunds = sameDay ? (data['refunds'] as num?)?.toInt() ?? 0 : 0;
      if (used >= AppLimits.freeDailyExtractions) {
        throw const QuotaExceededException(AppLimits.freeDailyExtractions);
      }
      // Field set must match firestore.rules (no extra timestamps).
      tx.set(_doc(uid), {'day': day, 'count': used + 1, 'refunds': refunds});
    });
  }

  /// Gives back a reserved extraction when the AI call failed.
  Future<void> refund(String uid) async {
    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(_doc(uid));
        final data = snap.data();
        if (data == null || data['day'] != today()) return;
        final used = (data['count'] as num?)?.toInt() ?? 0;
        final refunds = (data['refunds'] as num?)?.toInt() ?? 0;
        if (used <= 0 || refunds >= 3) return;
        tx.update(_doc(uid), {'count': used - 1, 'refunds': refunds + 1});
      });
    } catch (_) {}
  }
}
