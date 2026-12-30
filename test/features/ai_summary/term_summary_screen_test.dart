import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/theme/app_theme.dart';
import 'package:parentlink/features/ai_summary/data/fake_term_summary_service.dart';
import 'package:parentlink/features/ai_summary/domain/term_summary_models.dart';
import 'package:parentlink/features/ai_summary/presentation/term_summary_providers.dart';
import 'package:parentlink/features/ai_summary/presentation/term_summary_screen.dart';
import 'package:parentlink/features/auth/presentation/auth_controller.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';
import 'package:parentlink/features/students/presentation/students_provider.dart';

const _validText =
    'The student attends most days and works well in Mathematics. '
    'English is the strongest subject, while Biology needs more practice. '
    'A teacher note says the student helped a classmate. '
    'This AI draft is not an official school report.';

Future<ProviderContainer> _signedInContainer(
  FakeTermSummaryService fake, {
  Duration timeout = const Duration(milliseconds: 80),
}) async {
  final container = ProviderContainer(
    overrides: [
      schoolDataSourceProvider.overrideWithValue(
        SchoolDataSourceKind.inMemory,
      ),
      termSummaryServiceProvider.overrideWithValue(fake),
      termSummaryTimeoutProvider.overrideWithValue(timeout),
    ],
  );
  addTearDown(container.dispose);
  await container
      .read(authControllerProvider.notifier)
      .signIn(email: 'parent@parentlink.test', password: 'demo');
  await container.read(studentsProvider.future);
  return container;
}

Future<void> _pump(WidgetTester tester, ProviderContainer container) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: TermSummaryScreen(studentId: 's-101')),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _consent(WidgetTester tester) async {
  await tester.tap(find.text('Agree to use AI'));
  await tester.pumpAndSettle();
}

void main() {
  group('TermSummaryScreen AI flow', () {
    testWidgets('asks for consent and disclosure before any AI call', (
      tester,
    ) async {
      final fake = FakeTermSummaryService(
        result: TermSummaryResult.success(_validText),
      );
      final container = await _signedInContainer(fake);
      await _pump(tester, container);

      expect(find.text('Before we use AI'), findsOneWidget);
      expect(find.textContaining('AI-assisted'), findsOneWidget);
      expect(find.textContaining('does not send your child'), findsOneWidget);
      expect(fake.calls, 0);

      await _consent(tester);
      expect(fake.calls, 0);
      expect(find.text('Generate AI summary'), findsOneWidget);

      await tester.tap(find.text('Generate AI summary'));
      await tester.pumpAndSettle();

      expect(fake.calls, 1);
      expect(find.textContaining('AI-generated draft'), findsOneWidget);
      expect(find.textContaining('Mathematics'), findsOneWidget);
      expect(container.read(confirmedTermSummariesProvider), isEmpty);
    });

    testWidgets('saves the summary only after the parent confirms it', (
      tester,
    ) async {
      final fake = FakeTermSummaryService(
        result: TermSummaryResult.success(_validText),
      );
      final container = await _signedInContainer(fake);
      await _pump(tester, container);
      await _consent(tester);
      await tester.tap(find.text('Generate AI summary'));
      await tester.pumpAndSettle();

      expect(container.read(confirmedTermSummariesProvider), isEmpty);

      await tester.ensureVisible(find.text('Confirm summary'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm summary'));
      await tester.pumpAndSettle();

      final saved = container.read(confirmedTermSummariesProvider)['s-101'];
      expect(saved, isNotNull);
      expect(saved?.text, _validText);
      expect(find.textContaining('confirmed by you'), findsWidgets);
    });

    testWidgets('discard drops the draft without saving it', (tester) async {
      final fake = FakeTermSummaryService(
        result: TermSummaryResult.success(_validText),
      );
      final container = await _signedInContainer(fake);
      await _pump(tester, container);
      await _consent(tester);
      await tester.tap(find.text('Generate AI summary'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Discard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      expect(container.read(confirmedTermSummariesProvider), isEmpty);
      expect(find.textContaining('AI-generated draft'), findsNothing);
      expect(find.text('Generate AI summary'), findsOneWidget);
    });

    testWidgets('shows a refused answer and offers the template fallback', (
      tester,
    ) async {
      final fake = FakeTermSummaryService(
        result: TermSummaryResult.refused(
          'The AI refused to write this summary, so nothing was used.',
        ),
      );
      final container = await _signedInContainer(fake);
      await _pump(tester, container);
      await _consent(tester);
      await tester.tap(find.text('Generate AI summary'));
      await tester.pumpAndSettle();

      expect(find.text('The AI refused to write this summary'), findsOneWidget);
      expect(container.read(confirmedTermSummariesProvider), isEmpty);

      await tester.tap(find.text('Use template summary'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Template summary'), findsOneWidget);
      expect(find.textContaining('Mimi has an average score'), findsOneWidget);
    });

    testWidgets('shows a slow answer and allows a retry', (tester) async {
      final fake = FakeTermSummaryService(
        result: TermSummaryResult.success(_validText),
        delay: const Duration(milliseconds: 300),
      );
      final container = await _signedInContainer(
        fake,
        timeout: const Duration(milliseconds: 50),
      );
      await _pump(tester, container);
      await _consent(tester);
      await tester.tap(find.text('Generate AI summary'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.text('The AI is taking too long'), findsOneWidget);
      expect(container.read(confirmedTermSummariesProvider), isEmpty);

      fake.delay = Duration.zero;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.textContaining('AI-generated draft'), findsOneWidget);
    });

    testWidgets('rejects a wrong answer and does not show it', (tester) async {
      const wrong = 'Too short.';
      final fake = FakeTermSummaryService(
        result: TermSummaryResult.success(wrong),
      );
      final container = await _signedInContainer(fake);
      await _pump(tester, container);
      await _consent(tester);
      await tester.tap(find.text('Generate AI summary'));
      await tester.pumpAndSettle();

      expect(find.text('The AI answer looked wrong'), findsOneWidget);
      expect(find.text(wrong), findsNothing);
      expect(container.read(confirmedTermSummariesProvider), isEmpty);
    });

    testWidgets('rejects an answer that leaks the child name', (tester) async {
      final fake = FakeTermSummaryService(
        result: TermSummaryResult.success('Mimi $_validText'),
      );
      final container = await _signedInContainer(fake);
      await _pump(tester, container);
      await _consent(tester);
      await tester.tap(find.text('Generate AI summary'));
      await tester.pumpAndSettle();

      expect(find.text('The AI answer looked wrong'), findsOneWidget);
      expect(find.textContaining('personal details'), findsOneWidget);
    });

    testWidgets('template fallback works without any AI call', (tester) async {
      final fake = FakeTermSummaryService();
      final container = await _signedInContainer(fake);
      await _pump(tester, container);

      await tester.tap(find.text('Use template summary instead (no AI)'));
      await tester.pumpAndSettle();

      expect(fake.calls, 0);
      expect(find.textContaining('Template summary'), findsOneWidget);
      expect(container.read(confirmedTermSummariesProvider), isEmpty);
    });
  });
}
