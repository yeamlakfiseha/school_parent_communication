import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/network/api_exception.dart';
import 'package:parentlink/features/school_data/data/datasources/school_remote_datasource.dart';
import 'package:parentlink/features/school_data/domain/school_record.dart';

/// Answers every call with one canned body, like a mocked API response.
class _FakeApiClient implements ApiClient {
  _FakeApiClient(this.body);

  _FakeApiClient.failing(this.failure) : body = null;

  final Object? body;
  ApiException? failure;
  final paths = <String>[];
  final posts = <(String, Object?)>[];

  @override
  Future<Object?> postJson(String path, Object? body) async {
    posts.add((path, body));
    final error = failure;
    if (error != null) throw error;
    return null;
  }

  @override
  Future<Object?> getJson(String path, {Map<String, String>? query}) async {
    paths.add(path);
    final error = failure;
    if (error != null) throw error;
    return body;
  }
}

Map<String, dynamic> get _fullPayload => {
  'attendance': [
    {
      'id': 'a1',
      'studentId': 's-101',
      'date': '2026-12-20T08:00:00.000',
      'status': 'present',
      'recordedBy': 'Ms. Selam',
    },
  ],
  'grades': [
    {
      'id': 'g1',
      'studentId': 's-101',
      'subject': 'Mathematics',
      'score': 88,
      'term': 'Term 1',
      'date': '2026-12-18T00:00:00.000',
      'recordedBy': 'Ms. Selam',
    },
  ],
  'behaviorReports': [
    {
      'id': 'b1',
      'studentId': 's-101',
      'description': 'Helped a classmate.',
      'severity': 'low',
      'status': 'Positive note',
      'date': '2026-12-19T00:00:00.000',
      'reportedBy': 'Ms. Selam',
    },
  ],
  'checkInOut': [
    {
      'id': 'c1',
      'studentId': 's-101',
      'checkedIn': true,
      'time': '2026-12-20T07:42:00.000',
      'recordedBy': 'Gate staff',
    },
  ],
  'announcements': [
    {
      'id': 'n1',
      'title': 'Science afternoon',
      'message': 'Join us in the hall.',
      'kind': 'Event',
      'date': '2026-12-22T00:00:00.000',
      'createdBy': 'School office',
    },
  ],
  'schedule': [
    {
      'id': 'sc1',
      'title': 'Term 1 assessments',
      'startDate': '2026-12-26T00:00:00.000',
      'endDate': '2026-12-31T00:00:00.000',
      'description': 'Bring the required materials.',
    },
  ],
};

void main() {
  test('reads every record list from the REST answer', () async {
    final client = _FakeApiClient(_fullPayload);
    final dataSource = SchoolRemoteDataSource(client: client);

    final data = await dataSource.fetchSchoolData();

    expect(client.paths.single, '/api/school-data');
    expect(data.attendance.single.status, AttendanceStatus.present);
    expect(data.grades.single.score, 88);
    expect(data.behaviorReports.single.severity, BehaviorSeverity.low);
    expect(data.checkInOut.single.checkedIn, isTrue);
    expect(data.announcements.single.title, 'Science afternoon');
    expect(data.schedule.single.endDate, DateTime(2026, 12, 31));
  });

  test('accepts snake_case keys from the Express API', () async {
    final client = _FakeApiClient({
      'behavior_reports': [
        {
          'id': 'b1',
          'student_id': 's-101',
          'description': 'Needs a reminder.',
          'severity': 'medium',
          'status': 'Follow-up',
          'date': '2026-12-19T00:00:00.000',
          'reported_by': 'Mr. Dawit',
        },
      ],
      'check_in_out': [
        {
          'id': 'c1',
          'student_id': 's-101',
          'checked_in': false,
          'time': '2026-12-19T15:20:00.000',
          'recorded_by': 'Gate staff',
        },
      ],
    });

    final data = await SchoolRemoteDataSource(client: client).fetchSchoolData();

    expect(data.behaviorReports.single.studentId, 's-101');
    expect(data.behaviorReports.single.reportedBy, 'Mr. Dawit');
    expect(data.checkInOut.single.checkedIn, isFalse);
  });

  test('unwraps a data object', () async {
    final client = _FakeApiClient({'data': _fullPayload});

    final data = await SchoolRemoteDataSource(client: client).fetchSchoolData();

    expect(data.grades, hasLength(1));
    expect(data.schedule, hasLength(1));
  });

  test('an answer without lists gives empty records, not an error', () async {
    final client = _FakeApiClient({'attendance': []});

    final data = await SchoolRemoteDataSource(client: client).fetchSchoolData();

    expect(data.attendance, isEmpty);
    expect(data.grades, isEmpty);
    expect(data.announcements, isEmpty);
  });

  test('rejects a body that is not a JSON object', () async {
    final client = _FakeApiClient(['not', 'an', 'object']);

    expect(
      SchoolRemoteDataSource(client: client).fetchSchoolData(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiFailureKind.badResponse,
        ),
      ),
    );
  });

  test('rejects a list that is not a list', () async {
    final client = _FakeApiClient({'grades': 'none'});

    expect(
      SchoolRemoteDataSource(client: client).fetchSchoolData(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          contains('grades'),
        ),
      ),
    );
  });

  test('rejects an incomplete record', () async {
    final client = _FakeApiClient({
      'grades': [
        {'id': 'g1', 'studentId': 's-101'},
      ],
    });

    expect(
      SchoolRemoteDataSource(client: client).fetchSchoolData(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiFailureKind.badResponse,
        ),
      ),
    );
  });

  test('passes a network failure up to the caller', () async {
    const failure = ApiException(
      ApiFailureKind.network,
      'No connection to the school server.',
    );
    final client = _FakeApiClient.failing(failure);

    expect(
      SchoolRemoteDataSource(client: client).fetchSchoolData(),
      throwsA(same(failure)),
    );
  });
}
