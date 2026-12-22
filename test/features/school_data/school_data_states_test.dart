import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/features/parent/presentation/parent_home_screen.dart';
import 'package:parentlink/features/school_data/domain/school_record.dart';
import 'package:parentlink/features/school_data/domain/school_repository.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';

class _ControlledRepository implements SchoolRepository {
  final requests = <Completer<SchoolData>>[];

  @override
  Future<SchoolData> loadInitialData() {
    final request = Completer<SchoolData>();
    requests.add(request);
    return request.future;
  }

  // Also satisfies the persistence contract when the local-storage PR lands.
  Future<void> save(SchoolData data) async {}
}

const _emptySchoolData = SchoolData(
  attendance: [],
  grades: [],
  behaviorReports: [],
  checkInOut: [],
  announcements: [],
  schedule: [],
);

Future<void> _pump(WidgetTester tester, SchoolRepository repository) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [schoolRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        home: Scaffold(body: ParentHomeScreen(onOpenChild: (_) {})),
      ),
    ),
  );
}

void main() {
  testWidgets('shows loading, then the empty state', (tester) async {
    final repository = _ControlledRepository();
    await _pump(tester, repository);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.requests.single.complete(_emptySchoolData);
    await tester.pumpAndSettle();
    expect(find.text('No children linked yet'), findsOneWidget);
    expect(find.text('From the school'), findsNothing);
  });

  testWidgets('shows data after a failed request is retried', (tester) async {
    final repository = _ControlledRepository();
    await _pump(tester, repository);
    repository.requests.single.completeError(StateError('unavailable'));
    await tester.pump();
    await tester.pump();
    expect(find.text('School data could not be loaded.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(repository.requests, hasLength(2));
    repository.requests.last.complete(
      _emptySchoolData.copyWith(
        announcements: [
          SchoolAnnouncement(
            id: 'n1',
            title: 'Reading day',
            message: 'Bring a book.',
            kind: 'Event',
            date: DateTime(2026, 12, 1),
            createdBy: 'Office',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reading day'), findsOneWidget);
    expect(find.text('School data could not be loaded.'), findsNothing);
  });
}
