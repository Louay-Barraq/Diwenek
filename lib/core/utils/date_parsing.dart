import 'package:cloud_firestore/cloud_firestore.dart';

/// Parses a Firestore date field written either as a [Timestamp] (current
/// format) or as an ISO-8601 string (legacy format from early builds).
DateTime parseFirestoreDate(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
