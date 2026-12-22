import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/network/api_exception.dart';
import 'package:parentlink/features/school_data/data/datasources/school_remote_datasource.dart';
import 'package:parentlink/features/school_data/data/repositories/school_repository_impl.dart';

class _FakeClient implements ApiClient {
  _FakeClient({this.body, this.error});

  final Object? body;
  final ApiException? error;
  String? requestedPath;

  @override
  Future<Object?> getJson(String path, {Map<String, String>? query}) async {
    requestedPath = path;
    if (error != null) throw error!;
    return body;
  }

  @override
  Future<Object?> postJson(String path, Object? body) async {
    requestedPath = path;
    if (error != null) throw error!;
    return this.body;
  }
}

void main() {
  test('rejects an unknown status even after a valid record', () async {
    final client = _FakeClient(
      body: {
        'data': {
          'attendance': [
            {
              'id': 'a1',
              'student_id': 's1',
              'date': '2026-12-01T08:00:00Z',
              'status': 'present',
              'recorded_by': 'Teacher',
            },
            {
              'id': 'a2',
              'student_id': 's2',
              'date': '2026-12-01T08:00:00Z',
              'status': 'unknown',
              'recorded_by': 'Teacher',
            },
          ],
        },
      },
    );
    final repository = SchoolRepositoryImpl(
      SchoolRemoteDataSource(client: client),
    );

    await expectLater(
      repository.loadInitialData(),
      throwsA(
        isA<ApiException>()
            .having((e) => e.kind, 'kind', ApiFailureKind.badResponse)
            .having((e) => e.canRetry, 'canRetry', isFalse),
      ),
    );
    expect(client.requestedPath, '/api/school-data');
  });

  test('preserves authorization failures for the caller', () async {
    const failure = ApiException(
      ApiFailureKind.unauthorized,
      'Sign in again.',
      statusCode: 403,
    );
    final client = _FakeClient(error: failure);
    final repository = SchoolRepositoryImpl(
      SchoolRemoteDataSource(client: client, recordsPath: '/school/records'),
    );
    await expectLater(repository.loadInitialData(), throwsA(same(failure)));
    expect(client.requestedPath, '/school/records');
  });
}
