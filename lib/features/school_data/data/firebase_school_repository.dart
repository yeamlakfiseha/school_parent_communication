import '../domain/school_record.dart';
import '../domain/school_repository.dart';

/// Reads a Firestore document's data using the application's signed-in client.
/// A missing document is represented by null.
typedef SchoolDocumentReader = Future<Map<String, dynamic>?> Function();

/// Supply a reader backed by the authenticated Firestore SDK when configured.
class FirebaseSchoolRepository implements SchoolRepository {
  const FirebaseSchoolRepository({required this.readDocument});

  final SchoolDocumentReader readDocument;

  @override
  Future<SchoolData> loadInitialData() async {
    final document = await readDocument();
    return document == null ? emptySchoolData() : schoolDataFromJson(document);
  }
}

SchoolData emptySchoolData() => const SchoolData(
  attendance: [],
  grades: [],
  behaviorReports: [],
  checkInOut: [],
  announcements: [],
  schedule: [],
);

/// Decode all collections explicitly so a malformed response is surfaced as
/// an error instead of silently appearing as an empty school.
SchoolData schoolDataFromJson(Map<String, dynamic> json) {
  List<T> records<T>(String key, T Function(Map<String, dynamic>) decode) {
    final value = json[key];
    if (value is! List) {
      throw FormatException('Expected a list for $key.');
    }
    return value.map((item) {
      if (item is! Map<String, dynamic>) {
        throw FormatException('Expected an object in $key.');
      }
      return decode(item);
    }).toList();
  }

  return SchoolData(
    attendance: records('attendance', AttendanceRecord.fromJson),
    grades: records('grades', GradeRecord.fromJson),
    behaviorReports: records('behaviorReports', BehaviorReport.fromJson),
    checkInOut: records('checkInOut', CheckInOutRecord.fromJson),
    announcements: records('announcements', SchoolAnnouncement.fromJson),
    schedule: records('schedule', ScheduleItem.fromJson),
  );
}
