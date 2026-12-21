// Turns the JSON body of the school-data endpoint into the domain [SchoolData].
//
// The app and the Express API were written by different people, so the parser
// accepts `snake_case` keys as well as `camelCase`, and a `data` wrapper. A
// missing list becomes an empty list; a record that cannot be read is a
// [ApiException] instead of a crash in the middle of the parent screen.

import 'package:parentlink/core/network/api_exception.dart';
import 'package:parentlink/features/school_data/domain/school_record.dart';
import 'package:parentlink/features/school_data/domain/school_repository.dart';

/// One response of `GET /api/school-data`, read and validated.
class SchoolDataResponse {
  const SchoolDataResponse(this._json);

  final Map<String, dynamic> _json;

  /// Wraps a decoded JSON body.
  ///
  /// Throws [ApiException] with [ApiFailureKind.badResponse] when the body is
  /// not a JSON object.
  factory SchoolDataResponse.fromBody(Object? body) {
    if (body is! Map) {
      throw const ApiException(
        ApiFailureKind.badResponse,
        'The school server sent data the app cannot read.',
      );
    }
    final normalized = _normalizeKeys(body);
    if (normalized is! Map) {
      throw const ApiException(
        ApiFailureKind.badResponse,
        'The school server sent data the app cannot read.',
      );
    }
    final map = Map<String, dynamic>.from(normalized);
    final wrapped = _normalizeKeys(map['data']);
    return SchoolDataResponse(
      wrapped is Map ? Map<String, dynamic>.from(wrapped) : map,
    );
  }

  /// The records in domain form. Lists that the server left out are empty.
  SchoolData toDomain() => SchoolData(
    attendance: _records('attendance', AttendanceRecord.fromJson),
    grades: _records('grades', GradeRecord.fromJson),
    behaviorReports: _records('behaviorReports', BehaviorReport.fromJson),
    checkInOut: _records('checkInOut', CheckInOutRecord.fromJson),
    announcements: _records('announcements', SchoolAnnouncement.fromJson),
    schedule: _records('schedule', ScheduleItem.fromJson),
  );

  List<T> _records<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final value = _json[key];
    if (value == null) return const [];
    if (value is! List) {
      throw ApiException(
        ApiFailureKind.badResponse,
        'The school server sent "$key" in the wrong format.',
      );
    }
    final records = <T>[];
    for (final item in value) {
      if (item is! Map) {
        throw ApiException(
          ApiFailureKind.badResponse,
          'One "$key" record in the answer is not an object.',
        );
      }
      try {
        final normalized = _normalizeKeys(item);
        records.add(fromJson(Map<String, dynamic>.from(normalized as Map)));
      } catch (_) {
        throw ApiException(
          ApiFailureKind.badResponse,
          'One "$key" record in the answer is incomplete.',
        );
      }
    }
    return records;
  }
}

/// Rewrites `student_id` to `studentId` at every level, so one parser accepts
/// both naming styles.
Object? _normalizeKeys(Object? value) {
  if (value is Map) {
    return {
      for (final entry in value.entries)
        _camelCase('${entry.key}'): _normalizeKeys(entry.value),
    };
  }
  if (value is List) return value.map(_normalizeKeys).toList();
  return value;
}

String _camelCase(String key) {
  if (!key.contains('_')) return key;
  final parts = key.split('_').where((part) => part.isNotEmpty).toList();
  if (parts.isEmpty) return key;
  final buffer = StringBuffer(parts.first);
  for (final part in parts.skip(1)) {
    buffer
      ..write(part[0].toUpperCase())
      ..write(part.substring(1));
  }
  return buffer.toString();
}
