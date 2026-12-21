import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/features/school_data/data/in_memory_school_repository.dart';
import 'package:parentlink/features/school_data/data/firebase_school_repository.dart';
import 'package:parentlink/features/school_data/domain/school_record.dart';

Map<String, dynamic> _document() => {
  'attendance': [
    {
      'id': 'a1',
      'studentId': 's1',
      'date': '2026-12-01T08:00:00Z',
      'status': 'present',
      'recordedBy': 'Teacher',
    },
  ],
  'grades': [
    {
      'id': 'g1',
      'studentId': 's1',
      'subject': 'Math',
      'score': 90,
      'term': 'Term 1',
      'date': '2026-12-01T08:00:00Z',
      'recordedBy': 'Teacher',
    },
  ],
  'behaviorReports': [
    {
      'id': 'b1',
      'studentId': 's1',
      'description': 'Helped a classmate',
      'severity': 'low',
      'status': 'Positive note',
      'date': '2026-12-01T08:00:00Z',
      'reportedBy': 'Teacher',
    },
  ],
  'checkInOut': [
    {
      'id': 'c1',
      'studentId': 's1',
      'checkedIn': true,
      'time': '2026-12-01T08:00:00Z',
      'recordedBy': 'Gate staff',
    },
  ],
  'announcements': [
    {
      'id': 'n1',
      'title': 'Reading day',
      'message': 'Bring a book.',
      'kind': 'Event',
      'date': '2026-12-01T08:00:00Z',
      'createdBy': 'Office',
    },
  ],
  'schedule': [
    {
      'id': 'sc1',
      'title': 'Assessment',
      'startDate': '2026-12-01T08:00:00Z',
      'endDate': '2026-12-01T09:00:00Z',
      'description': 'Math assessment',
    },
  ],
};

void main() {
  test('local repository returns usable school records', () async {
    final data = await InMemorySchoolRepository().loadInitialData();
    expect(data.attendance, isNotEmpty);
    expect(data.grades, isNotEmpty);
    expect(data.announcements, isNotEmpty);
  });

  group('Firebase school repository', () {
    test('decodes the document returned by the signed-in reader', () async {
      final repository = FirebaseSchoolRepository(
        readDocument: () async => _document(),
      );
      final data = await repository.loadInitialData();
      expect(data.attendance.single.studentId, 's1');
      expect(data.attendance.single.status, AttendanceStatus.present);
      expect(data.grades.single.subject, 'Math');
      expect(data.behaviorReports.single.severity, BehaviorSeverity.low);
      expect(data.checkInOut.single.checkedIn, isTrue);
      expect(data.announcements.single.title, 'Reading day');
      expect(data.schedule.single.title, 'Assessment');
    });

    test('returns empty data for a missing document', () async {
      final repository = FirebaseSchoolRepository(
        readDocument: () async => null,
      );
      expect((await repository.loadInitialData()).grades, isEmpty);
    });

    test('surfaces permission and malformed document errors', () async {
      final denied = FirebaseSchoolRepository(
        readDocument: () async => throw StateError('permission denied'),
      );
      await expectLater(denied.loadInitialData(), throwsStateError);
      final malformed = FirebaseSchoolRepository(
        readDocument: () async => {'attendance': 'invalid'},
      );
      await expectLater(malformed.loadInitialData(), throwsFormatException);
    });
  });
}
