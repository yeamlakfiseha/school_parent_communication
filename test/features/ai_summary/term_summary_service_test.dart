import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/network/api_exception.dart';
import 'package:parentlink/features/ai_summary/data/backend_term_summary_service.dart';
import 'package:parentlink/features/ai_summary/data/fake_term_summary_service.dart';
import 'package:parentlink/features/ai_summary/domain/term_summary_models.dart';
import 'package:parentlink/features/parent/domain/child_records.dart';
import 'package:parentlink/features/school_data/domain/school_record.dart';

class _FakeApiClient implements ApiClient {
  _FakeApiClient({this.body, this.error});

  Object? body;
  Object? error;
  int calls = 0;
  String? lastPath;
  Object? lastBody;

  @override
  Future<Object?> getJson(String path, {Map<String, String>? query}) async =>
      throw UnimplementedError();

  @override
  Future<Object?> postJson(String path, Object? body) async {
    calls++;
    lastPath = path;
    lastBody = body;
    final failure = error;
    if (failure != null) throw failure;
    return this.body;
  }
}

TermSummaryRequest _request() => const TermSummaryRequest(
  term: 'Term 1',
  present: 2,
  late: 1,
  absent: 0,
  grades: [TermSummaryGradeInput(subject: 'Mathematics', score: 88)],
  behavior: [
    TermSummaryBehaviorInput(
      description: 'Helped a classmate.',
      severity: BehaviorSeverity.low,
    ),
  ],
);

const _validText =
    'The student attends most days and does well in Mathematics. '
    'A behavior note says the student helped a classmate. '
    'This draft is not an official school report.';

void main() {
  group('TermSummaryRequest', () {
    test('sends aggregate records and no name or student ID', () {
      final records = ChildRecords(
        attendance: [
          AttendanceRecord(
            id: 'a1',
            studentId: 's-101',
            date: DateTime(2026, 11, 26),
            status: AttendanceStatus.present,
            recordedBy: 'Ms. Selam',
          ),
          AttendanceRecord(
            id: 'a2',
            studentId: 's-101',
            date: DateTime(2026, 11, 25),
            status: AttendanceStatus.late,
            recordedBy: 'Ms. Selam',
          ),
          AttendanceRecord(
            id: 'a3',
            studentId: 's-101',
            date: DateTime(2026, 11, 24),
            status: AttendanceStatus.absent,
            recordedBy: 'Ms. Selam',
          ),
        ],
        grades: [
          GradeRecord(
            id: 'g1',
            studentId: 's-101',
            subject: 'Mathematics',
            score: 88,
            term: 'Term 1',
            date: DateTime(2026, 11, 26),
            recordedBy: 'Ms. Selam',
          ),
        ],
        behaviorReports: [
          BehaviorReport(
            id: 'b1',
            studentId: 's-101',
            description: 'Mimi helped s-101 during group work.',
            severity: BehaviorSeverity.low,
            status: 'Positive note',
            date: DateTime(2026, 11, 26),
            reportedBy: 'Ms. Selam',
          ),
        ],
        checkIns: const [],
      );

      final request = TermSummaryRequest.fromRecords(
        records: records,
        term: 'Term 1',
        studentName: 'Mimi Bekele',
        studentId: 's-101',
      );
      final json = request.toJson();

      expect(json['term'], 'Term 1');
      expect(json['attendance'], {'present': 1, 'late': 1, 'absent': 1});
      expect(json['grades'], [
        {'subject': 'Mathematics', 'score': 88},
      ]);
      expect(
        (json['behavior'] as List).single,
        {
          'description': 'the student helped the student during group work.',
          'severity': 'low',
        },
      );
      final encoded = json.toString().toLowerCase();
      expect(encoded, isNot(contains('mimi')));
      expect(encoded, isNot(contains('bekele')));
      expect(encoded, isNot(contains('s-101')));
    });
  });

  group('TermSummaryGuard', () {
    test('accepts a normal answer', () {
      final result = TermSummaryGuard.check(
        _validText,
        forbiddenTerms: const ['Mimi', 's-101'],
      );
      expect(result.status, TermSummaryStatus.success);
      expect(result.text, _validText);
    });

    test('rejects empty, short and long answers as invalid', () {
      for (final text in ['', 'Too short.', 'a' * 1300]) {
        final result = TermSummaryGuard.check(text);
        expect(result.status, TermSummaryStatus.invalid);
      }
    });

    test('rejects unsafe content and personal details as invalid', () {
      expect(
        TermSummaryGuard.check('$_validText https://example.com').status,
        TermSummaryStatus.invalid,
      );
      expect(
        TermSummaryGuard.check('$_validText <script>x</script>').status,
        TermSummaryStatus.invalid,
      );
      final leaked = TermSummaryGuard.check(
        'Mimi $_validText that mentions a name.',
        forbiddenTerms: const ['Mimi'],
      );
      expect(leaked.status, TermSummaryStatus.invalid);
      expect(leaked.message, contains('personal details'));
    });

    test('classifies a refusal answer as refused', () {
      final result = TermSummaryGuard.check(
        "I can't help with that request because it is not allowed at all.",
      );
      expect(result.status, TermSummaryStatus.refused);
    });
  });

  group('buildTemplateTermSummary', () {
    test('describes the same records locally without AI', () {
      final records = ChildRecords(
        attendance: const [],
        grades: [
          GradeRecord(
            id: 'g1',
            studentId: 's-101',
            subject: 'Mathematics',
            score: 90,
            term: 'Term 1',
            date: DateTime(2026, 11, 26),
            recordedBy: 'Ms. Selam',
          ),
          GradeRecord(
            id: 'g2',
            studentId: 's-101',
            subject: 'Biology',
            score: 70,
            term: 'Term 1',
            date: DateTime(2026, 11, 25),
            recordedBy: 'Ms. Selam',
          ),
        ],
        behaviorReports: const [],
        checkIns: const [],
      );

      final text = buildTemplateTermSummary(
        studentName: 'Mimi Bekele',
        records: records,
      );

      expect(text, contains('Mimi has an average score of 80%'));
      expect(text, contains('Mathematics'));
      expect(text, contains('Biology'));
      expect(text, contains('no high-priority behavior concerns'));
    });
  });

  group('BackendTermSummaryService', () {
    test('posts the anonymous payload to our server and reads summary', () async {
      final client = _FakeApiClient(body: {'summary': _validText});
      final service = BackendTermSummaryService(client: client);
      final result = await service.summarize(_request());

      expect(result.status, TermSummaryStatus.success);
      expect(result.text, _validText);
      expect(client.calls, 1);
      expect(client.lastPath, '/api/term-summary');
      expect((client.lastBody as Map)['term'], 'Term 1');
    });

    test('maps status codes to refused, slow, invalid and unavailable', () async {
      Future<TermSummaryResult> resultFor(Object? body, Object? error) =>
          BackendTermSummaryService(
            client: _FakeApiClient(body: body, error: error),
          ).summarize(_request());

      expect(
        (await resultFor(
          null,
          const ApiException(ApiFailureKind.server, 'refused', statusCode: 422),
        )).status,
        TermSummaryStatus.refused,
      );
      expect(
        (await resultFor(
          null,
          const ApiException(ApiFailureKind.server, 'slow', statusCode: 504),
        )).status,
        TermSummaryStatus.slow,
      );
      expect(
        (await resultFor(
          null,
          const ApiException(ApiFailureKind.timeout, 'timeout'),
        )).status,
        TermSummaryStatus.slow,
      );
      expect(
        (await resultFor(
          null,
          const ApiException(ApiFailureKind.server, 'wrong', statusCode: 502),
        )).status,
        TermSummaryStatus.invalid,
      );
      expect(
        (await resultFor({'summary': 5}, null)).status,
        TermSummaryStatus.invalid,
      );
      expect(
        (await resultFor(
          null,
          const ApiException(ApiFailureKind.network, 'down'),
        )).status,
        TermSummaryStatus.unavailable,
      );
    });

    test('reports a slow answer when the app timeout expires', () async {
      // A completer-backed client keeps the request open past the timeout.
      final hanging = _HangingApiClient();
      final service = BackendTermSummaryService(
        client: hanging,
        timeout: const Duration(milliseconds: 20),
      );
      final result = await service.summarize(_request());
      expect(result.status, TermSummaryStatus.slow);
    });
  });

  group('FakeTermSummaryService', () {
    test('records requests and returns the configured result', () async {
      final fake = FakeTermSummaryService(
        result: TermSummaryResult.refused('No.'),
      );
      final result = await fake.summarize(_request());

      expect(result.status, TermSummaryStatus.refused);
      expect(fake.calls, 1);
      expect(fake.lastRequest?.term, 'Term 1');
    });
  });
}

class _HangingApiClient implements ApiClient {
  @override
  Future<Object?> getJson(String path, {Map<String, String>? query}) async =>
      throw UnimplementedError();

  @override
  Future<Object?> postJson(String path, Object? body) => Completer<Object?>()
      .future; // never completes, so the service timeout fires
}
