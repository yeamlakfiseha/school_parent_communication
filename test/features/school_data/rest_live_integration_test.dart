// A real REST round trip: a local HTTP server, a real socket and the real
// client. No fake client is used here, so this proves the user story
// "the parent opens the app and the school records come from the server".
//
// Test 3 needs the REST switch, so it only runs with the flag:
//   flutter test test/features/school_data/rest_live_integration_test.dart \
//     --dart-define=USE_REST_API=true \
//     --dart-define=API_BASE_URL=http://127.0.0.1:3999

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/theme/app_theme.dart';
import 'package:parentlink/features/auth/presentation/auth_controller.dart';
import 'package:parentlink/features/parent/presentation/parent_home_screen.dart';
import 'package:parentlink/core/network/network_providers.dart';
import 'package:parentlink/features/school_data/data/datasources/school_remote_datasource.dart';
import 'package:parentlink/features/school_data/data/repositories/school_repository_impl.dart';
import 'package:parentlink/features/school_data/domain/school_repository.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';

const int _port = 3999;

const Map<String, Object> _answer = {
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
  // flutter_test answers every HTTP call with 400 unless real sockets are
  // allowed, and this suite needs them.
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;

  late HttpServer server;

  setUp(() async {
    HttpOverrides.global = null;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, _port);
    server.listen((request) async {
      if (request.uri.path != '/api/school-data') {
        request.response.statusCode = 404;
        await request.response.close();
        return;
      }
      if (request.method == 'GET') {
        request.response.headers.contentType = ContentType.json;
        request.response.write(jsonEncode(_answer));
      } else {
        request.response.statusCode = 204;
      }
      await request.response.close();
    });
  });

  tearDown(() => server.close(force: true));

  test('the REST data source reads all six lists over a socket', () async {
    final client = HttpApiClient(baseUrl: 'http://127.0.0.1:$_port');
    addTearDown(client.close);

    final SchoolData data = await SchoolRepositoryImpl(
      SchoolRemoteDataSource(client: client),
    ).loadInitialData();

    expect(data.attendance, hasLength(1));
    expect(data.grades.single.subject, 'Mathematics');
    expect(data.behaviorReports, hasLength(1));
    expect(data.checkInOut, hasLength(1));
    expect(data.announcements, hasLength(1));
    expect(data.schedule, hasLength(1));
  });

  test(
    'the parent screen provider serves the records from the server',
    () async {
      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWithValue(
            HttpApiClient(baseUrl: 'http://127.0.0.1:$_port'),
          ),
          schoolDataSourceProvider.overrideWithValue(
            SchoolDataSourceKind.restApi,
          ),
        ],
      );
      addTearDown(container.dispose);

      final data = await container.read(schoolDataProvider.future);

      expect(data.grades.single.score, 88);
      expect(data.schedule.single.title, 'Term 1 assessments');
    },
  );

  testWidgets(
    'with USE_REST_API=true the parent home shows the server announcement',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // A real socket only runs inside runAsync.
      await tester.runAsync(() async {
        await container
            .read(authControllerProvider.notifier)
            .signIn(email: 'parent@parentlink.test', password: 'demo');
        await container.read(schoolDataProvider.future);
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(body: ParentHomeScreen(onOpenChild: (_) {})),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Science afternoon'), findsOneWidget);
    },
    // Runs only with --dart-define=USE_REST_API=true and API_BASE_URL.
    skip: !useRestApi,
  );

  test(
    'with USE_REST_API=true the default providers read from REST',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(apiBaseUrl, 'http://127.0.0.1:$_port');
      expect(
        container.read(schoolDataSourceProvider),
        SchoolDataSourceKind.restApi,
      );

      final data = await container.read(schoolDataProvider.future);

      expect(data.attendance.single.studentId, 's-101');
      expect(data.announcements.single.title, 'Science afternoon');
    },
    skip: useRestApi
        ? false
        : 'Runs with --dart-define=USE_REST_API=true and API_BASE_URL',
  );
}
