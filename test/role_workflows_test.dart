import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/app.dart';
import 'package:parentlink/features/admin/presentation/admin_screens.dart';
import 'package:parentlink/features/leadership/presentation/leadership_screens.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';
import 'package:parentlink/features/users/presentation/users_provider.dart';

Future<void> _signIn(WidgetTester tester, String email) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        schoolDataSourceProvider.overrideWithValue(
          SchoolDataSourceKind.inMemory,
        ),
      ],
      child: const ParentLinkApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).at(0), email);
  await tester.enterText(find.byType(TextField).at(1), 'demo');
  await tester.ensureVisible(find.text('Sign in'));
  await tester.tap(find.text('Sign in'));
  await tester.pumpAndSettle();
}

Future<void> _openDrawerPage(WidgetTester tester, String label) async {
  await tester.tap(find.byIcon(Icons.menu));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a school leader posts an announcement', (tester) async {
    await _signIn(tester, 'leader@parentlink.test');
    await _openDrawerPage(tester, 'Post update / schedule');
    expect(find.text('Create an update'), findsOneWidget);

    await tester.ensureVisible(find.text('Post announcement'));
    await tester.tap(find.text('Post announcement'));
    await tester.pump();
    expect(find.text('Add a title and message first.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Reading day');
    await tester.enterText(find.byType(TextField).at(1), 'Bring a book.');
    await tester.ensureVisible(find.text('Post announcement'));
    await tester.tap(find.text('Post announcement'));
    await tester.pump();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PostAnnouncementScreen)),
    );
    expect(
      container.read(schoolDataProvider).requireValue.announcements.first.title,
      'Reading day',
    );
  });

  testWidgets('an administrator adds a demo account', (tester) async {
    await _signIn(tester, 'admin@parentlink.test');
    await _openDrawerPage(tester, 'Manage users');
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
    await tester.pump();
    expect(find.text('Demo account added.'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ManageUsersScreen)),
    );
    expect(
      container
          .read(usersProvider)
          .any((user) => user.email == 'aster@example.test'),
      isTrue,
    );
  });
}
