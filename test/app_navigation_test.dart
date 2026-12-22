// Generated with Claude, reviewed by Tamirat Petros

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/app.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';

/// Tests have no local storage plugin, so they pin the in-memory source.
Widget _app() => ProviderScope(
  overrides: [
    schoolDataSourceProvider.overrideWithValue(SchoolDataSourceKind.inMemory),
  ],
  child: const ParentLinkApp(),
);

void main() {
  testWidgets('parent can open the child detail screen from the drawer', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('ParentLink'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).at(0),
      'parent@parentlink.test',
    );
    await tester.enterText(find.byType(TextField).at(1), 'demo');
    await tester.ensureVisible(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Your children'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Child detail'));
    await tester.pumpAndSettle();

    expect(find.text('Mimi Bekele'), findsOneWidget);
    expect(find.text('Attendance'), findsOneWidget);
    expect(find.text('Grades'), findsOneWidget);
    expect(find.text('Behavior'), findsOneWidget);
    expect(find.text('Check-in/out'), findsOneWidget);
  });

  testWidgets('teacher can navigate to the report entry form', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).at(0),
      'teacher@parentlink.test',
    );
    await tester.enterText(find.byType(TextField).at(1), 'demo');
    await tester.ensureVisible(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Your class'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add grade / behavior'));
    await tester.pumpAndSettle();

    expect(find.text('Add a report'), findsOneWidget);
    expect(find.text('Save report'), findsOneWidget);
  });
}
