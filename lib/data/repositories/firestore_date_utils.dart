import 'package:cloud_firestore/cloud_firestore.dart';

/// Converts a [DateTime] to a Firestore [Timestamp].
Timestamp toTimestamp(DateTime date) => Timestamp.fromDate(date);

/// Parses either a Firestore [Timestamp] or an ISO-8601 [String] into [DateTime].
DateTime parseFirestoreDate(dynamic value, {DateTime? fallback}) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is String) {
    return DateTime.tryParse(value) ?? fallback ?? DateTime.now();
  }
  return fallback ?? DateTime.now();
}
