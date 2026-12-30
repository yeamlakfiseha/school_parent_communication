import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';
import 'package:parentlink/features/teacher/presentation/teacher_screens.dart';

void main() {
  for (final width in [360.0, 900.0]) {
    for (final scale in [1.0, 1.8]) {
      for (final screen in <String, Widget>{
        'attendance': const TeacherHomeScreen(),
        'report entry': const ReportEntryScreen(),
      }.entries) {
        testWidgets('${screen.key} at $width px and ${scale}x text', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 800);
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
              child: MaterialApp(
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: Scaffold(body: screen.value),
              ),
            ),
          );
          await tester.pumpAndSettle();
          if (screen.key == 'attendance') {
            expect(find.text('Your class'), findsOneWidget);
            expect(find.bySemanticsLabel(RegExp('Check-in')), findsWidgets);
          } else {
            expect(find.text('Add a report'), findsOneWidget);
            await tester.ensureVisible(find.text('Save report'));
            expect(find.text('Save report'), findsOneWidget);
          }
          semantics.dispose();
        });
      }
    }
  }
}
