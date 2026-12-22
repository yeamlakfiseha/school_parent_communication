import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/network/api_exception.dart';
import 'package:parentlink/features/school_data/data/datasources/school_remote_datasource.dart';
import 'package:parentlink/features/school_data/data/repositories/school_repository_impl.dart';
import 'package:parentlink/features/school_data/domain/school_repository.dart';
import 'package:parentlink/features/school_data/domain/school_record.dart';

class _StubApiClient implements ApiClient {
  _StubApiClient({this.body, this.failure});

  final Object? body;
  final ApiException? failure;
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
    final error = failure;
    if (error != null) throw error;
    return body;
  }
}

void main() {
  test('returns the records from the REST service', () async {
    final repository = SchoolRepositoryImpl(
      SchoolRemoteDataSource(
        client: _StubApiClient(
          body: {
            'attendance': [
              {
                'id': 'a1',
                'studentId': 's-101',
                'date': '2026-12-20T08:00:00.000',
                'status': 'late',
                'recordedBy': 'Ms. Selam',
              },
            ],
          },
        ),
      ),
    );

    final data = await repository.loadInitialData();

    expect(data.attendance.single.status, AttendanceStatus.late);
    expect(data.grades, isEmpty);
  });

  test('passes a timeout up so the screen can retry', () async {
    const failure = ApiException(
      ApiFailureKind.timeout,
      'The school server took too long to answer. Try again.',
    );
    final repository = SchoolRepositoryImpl(
      SchoolRemoteDataSource(client: _StubApiClient(failure: failure)),
    );

    await expectLater(
      repository.loadInitialData(),
      throwsA(
        isA<ApiException>()
            .having((error) => error.kind, 'kind', ApiFailureKind.timeout)
            .having((error) => error.canRetry, 'canRetry', isTrue),
      ),
    );
  });

  test('implements the shared contract, so save reaches the server', () async {
    final client = _StubApiClient(
      body: {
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
      },
    );
    final SchoolRepository repository = SchoolRepositoryImpl(
      SchoolRemoteDataSource(client: client),
    );

    final data = await repository.loadInitialData();
    await repository.save(data);

    expect(client.posts.single.$1, '/api/school-data');
    expect((client.posts.single.$2 as Map)['grades'], hasLength(1));
  });

  test('passes a bad response up as a bad response', () async {
    final repository = SchoolRepositoryImpl(
      SchoolRemoteDataSource(client: _StubApiClient(body: {'grades': 3})),
    );

    await expectLater(
      repository.loadInitialData(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiFailureKind.badResponse,
        ),
      ),
    );
  });
}
