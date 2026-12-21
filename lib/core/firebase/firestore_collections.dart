import 'package:cloud_firestore/cloud_firestore.dart';

abstract final class FirestoreCollections {
  static const users = 'users';
  static const students = 'students';
  static const attendance = 'attendance';
  static const grades = 'grades';
  static const behaviorReports = 'behavior_reports';
  static const checkInOut = 'check_in_out';
  static const announcements = 'announcements';
  static const schedule = 'schedule';
  static const conversations = 'conversations';
  static const messages = 'messages';
}

/// Normalizes Firestore [Timestamp], [DateTime], or ISO-8601 strings to ISO-8601.
String normalizeFirestoreTimestamp(Object? value) {
  if (value is Timestamp) {
    return value.toDate().toUtc().toIso8601String();
  }
  if (value is DateTime) {
    return value.toUtc().toIso8601String();
  }
  if (value is String && value.trim().isNotEmpty) {
    return value;
  }
  throw const FormatException('Expected a Timestamp, DateTime, or ISO-8601 string.');
}

/// Converts Firestore document fields containing [Timestamp]s into JSON-safe values.
Map<String, dynamic> normalizeFirestoreDoc(
  String id,
  Map<String, dynamic> data, {
  List<String> timestampFields = const ['date', 'createdAt'],
}) {
  final normalized = Map<String, dynamic>.from(data);
  normalized['id'] ??= id;
  for (final field in timestampFields) {
    if (normalized.containsKey(field) && normalized[field] != null) {
      normalized[field] = normalizeFirestoreTimestamp(normalized[field]);
    }
  }
  return normalized;
}
