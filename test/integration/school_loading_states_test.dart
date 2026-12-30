import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/features/ai_summary/presentation/term_summary_screen.dart';
import 'package:parentlink/features/community/presentation/community_screens.dart';
import 'package:parentlink/features/leadership/presentation/leadership_screens.dart';
import 'package:parentlink/features/parent/presentation/child_detail_screen.dart';
import 'package:parentlink/features/parent/presentation/parent_home_screen.dart';
import 'package:parentlink/features/school_data/domain/school_repository.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';
import 'package:parentlink/features/teacher/presentation/teacher_screens.dart';

class _ControlledRepository implements SchoolRepository {
  final requests = <Completer<SchoolData>>[];

  @override
  Future<SchoolData> loadInitialData() {
    final request = Completer<SchoolData>();
    requests.add(request);
    return request.future;
  }

  @override
  Future<void> save(SchoolData data) async {}
}

const _empty = SchoolData(
  attendance: [],
  grades: [],
  behaviorReports: [],
  checkInOut: [],
  announcements: [],
  schedule: [],
);

void main() {
  final screens = <String, Widget>{
    'parent home': ParentHomeScreen(onOpenChild: (_) {}),
    'child detail': ChildDetailScreen(studentId: 's-101', onOpenChild: (_) {}),
    'teacher home': const TeacherHomeScreen(),
    'school overview': const SchoolOverviewScreen(),
    'school updates': const AnnouncementsScreen(),
    'term summary': const TermSummaryScreen(studentId: 's-101'),
  };

  for (final entry in screens.entries) {
    testWidgets('${entry.key} shows loading and can retry a failed load', (
      tester,
    ) async {
      final repository = _ControlledRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [schoolRepositoryProvider.overrideWithValue(repository)],
          child: MaterialApp(home: Scaffold(body: entry.value)),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      repository.requests.single.completeError(StateError('offline'));
      await tester.pump();
      await tester.pump();
      expect(find.text('School data could not be loaded.'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(repository.requests, hasLength(2));
      repository.requests.last.complete(_empty);
      await tester.pump();
      await tester.pump();
      expect(find.text('School data could not be loaded.'), findsNothing);
    });
  }

  testWidgets('empty school updates explain both empty tabs', (tester) async {
    final repository = _ControlledRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [schoolRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: Scaffold(body: AnnouncementsScreen())),
      ),
    );
    repository.requests.single.complete(_empty);
    await tester.pumpAndSettle();
    expect(find.text('No announcements yet.'), findsOneWidget);
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('No scheduled events yet.'), findsOneWidget);
  });
}
