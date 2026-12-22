// Proves the REST data reaches the Riverpod providers the parent screens read.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/network/api_exception.dart';
import 'package:parentlink/features/school_data/data/datasources/school_remote_datasource.dart';
import 'package:parentlink/features/school_data/data/repositories/school_repository_impl.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';

class _StubApiClient implements ApiClient {
  _StubApiClient({this.body, this.failure});

  final Object? body;
  final ApiException? failure;

  @override
  Future<Object?> postJson(String path, Object? body) async {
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

ProviderContainer _containerWith(ApiClient client) => ProviderContainer(
  overrides: [
    schoolRepositoryProvider.overrideWithValue(
      SchoolRepositoryImpl(SchoolRemoteDataSource(client: client)),
    ),
  ],
);

void main() {
  test('the school data provider serves REST records', () async {
    final container = _containerWith(
      _StubApiClient(
        body: {
          'grades': [
            {
              'id': 'g1',
              'studentId': 's-101',
              'subject': 'Biology',
              'score': 79,
              'term': 'Term 1',
              'date': '2026-12-17T00:00:00.000',
              'recordedBy': 'Ms. Selam',
            },
          ],
        },
      ),
    );
    addTearDown(container.dispose);

    final data = await container.read(schoolDataProvider.future);

    expect(data.grades.single.subject, 'Biology');
    expect(data.grades.single.score, 79);
  });

  test('a REST failure becomes the provider error state', () async {
    const failure = ApiException(
      ApiFailureKind.network,
      'No connection to the school server. Check the internet and try again.',
    );
    final container = _containerWith(_StubApiClient(failure: failure));
    addTearDown(container.dispose);
    // Keep the provider alive so the error state can be read afterwards.
    final subscription = container.listen(schoolDataProvider, (_, _) {});
    addTearDown(subscription.close);

    Object? caught;
    try {
      await container.read(schoolDataProvider.future);
    } catch (error) {
      caught = error;
    }
    expect(caught, same(failure));
    final state = container.read(schoolDataProvider);
    expect(state.hasError, isTrue);
    expect(state.error, same(failure));
    expect(state.hasValue, isFalse);
  });
}
