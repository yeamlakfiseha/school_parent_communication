import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/app.dart';
import 'package:parentlink/features/school_data/domain/school_record.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';
import 'package:parentlink/features/users/presentation/users_provider.dart';

Future<ProviderContainer> _signIn(WidgetTester tester, String email) async {
  final container = ProviderContainer(
    overrides: [
      schoolDataSourceProvider.overrideWithValue(SchoolDataSourceKind.inMemory),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const ParentLinkApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).at(0), email);
  await tester.enterText(find.byType(TextField).at(1), 'demo');
  await tester.ensureVisible(find.text('Sign in'));
  await tester.tap(find.text('Sign in'));
  await tester.pumpAndSettle();
  return container;
}

Future<void> _openPage(WidgetTester tester, String label) async {
  await tester.tap(find.byIcon(Icons.menu));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('parent opens a linked child and sees record sections', (
    tester,
  ) async {
    await _signIn(tester, 'parent@parentlink.test');
    await _openPage(tester, 'Child detail');
    expect(find.text('Mimi Bekele'), findsOneWidget);
    for (final section in [
      'Attendance',
      'Grades',
      'Behavior',
      'Check-in/out',
    ]) {
      expect(find.text(section), findsOneWidget);
    }
  });

  testWidgets('teacher attendance reaches the school repository', (
    tester,
  ) async {
    final container = await _signIn(tester, 'teacher@parentlink.test');
    await tester.tap(find.text('Absent').first);
    await tester.pumpAndSettle();
    final repository = container.read(schoolRepositoryProvider);
    final records = (await repository.loadInitialData()).attendance;
    expect(
      records.any((record) => record.status == AttendanceStatus.absent),
      isTrue,
    );
  });

  testWidgets('leader publishes an announcement to the repository', (
    tester,
  ) async {
    final container = await _signIn(tester, 'leader@parentlink.test');
    await _openPage(tester, 'Post update / schedule');
    await tester.enterText(find.byType(TextField).at(0), 'Reading day');
    await tester.enterText(find.byType(TextField).at(1), 'Bring a book.');
    await tester.ensureVisible(find.text('Post announcement'));
    await tester.tap(find.text('Post announcement'));
    await tester.pumpAndSettle();
    final data = await container
        .read(schoolRepositoryProvider)
        .loadInitialData();
    expect(
      data.announcements.any((item) => item.title == 'Reading day'),
      isTrue,
    );
  });

  testWidgets('administrator adds a user through the app', (tester) async {
    final container = await _signIn(tester, 'admin@parentlink.test');
    await _openPage(tester, 'Manage users');
    await tester.tap(find.text('Add a user'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Full name'),
      'Aster',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Email address'),
      'aster@example.test',
    );
    await tester.ensureVisible(find.text('Add account'));
    await tester.tap(find.text('Add account'));
    await tester.pumpAndSettle();
    expect(
      container
          .read(usersProvider)
          .any((user) => user.email == 'aster@example.test'),
      isTrue,
    );
  });
}
