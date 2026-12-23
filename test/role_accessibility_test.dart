import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/app.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';

void main() {
  const roles = {
    'parent': 'Home',
    'teacher': 'Class & attendance',
    'leader': 'School overview',
    'admin': 'Manage users',
  };

  for (final entry in roles.entries) {
    testWidgets('${entry.key} navigation fits a small screen', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final semantics = tester.ensureSemantics();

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
      await tester.enterText(
        find.byType(TextField).first,
        '${entry.key}@parentlink.test',
      );
      await tester.enterText(find.byType(TextField).last, 'demo');
      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Sign out'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(find.text(entry.value), findsWidgets);
      expect(
        find.bySemanticsLabel(RegExp(RegExp.escape(entry.value))),
        findsWidgets,
      );
      semantics.dispose();
    });
  }
}
