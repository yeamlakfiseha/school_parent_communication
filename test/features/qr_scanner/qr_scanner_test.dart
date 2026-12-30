import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/features/qr_scanner/domain/camera_scanner_service.dart';
import 'package:parentlink/features/qr_scanner/presentation/qr_scanner_providers.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';
import 'package:parentlink/features/students/domain/student.dart';
import 'package:parentlink/features/students/presentation/students_provider.dart';
import 'package:parentlink/features/teacher/presentation/teacher_screens.dart';

class _FakeCameraScannerService implements CameraScannerService {
  _FakeCameraScannerService(this.outcome);

  CameraPermissionOutcome outcome;
  int requestCalls = 0;
  int openSettingsCalls = 0;

  @override
  Future<CameraPermissionOutcome> checkPermission() async => outcome;

  @override
  Future<CameraPermissionOutcome> requestPermission() async {
    requestCalls++;
    return outcome;
  }

  @override
  Future<bool> openAppSettings() async {
    openSettingsCalls++;
    return true;
  }
}

class _FixedStudentsController extends StudentsController {
  _FixedStudentsController(this.students);
  final List<Student> students;

  @override
  Future<List<Student>> build() async => students;
}

const _sampleStudents = [
  Student(id: 's-101', name: 'Hanna Abebe', grade: 'Grade 5', section: 'A'),
  Student(id: 's-102', name: 'Dawit Tadesse', grade: 'Grade 6', section: 'B'),
];

void main() {
  group('cameraPermissionMessage', () {
    test('returns a distinct non-empty message for every outcome', () {
      final messages = CameraPermissionOutcome.values
          .map(cameraPermissionMessage)
          .toList();
      for (final message in messages) {
        expect(message.trim(), isNotEmpty);
      }
      expect(messages.toSet(), hasLength(CameraPermissionOutcome.values.length));
    });
  });

  group('parseStudentIdFromQr', () {
    test('parses raw and prefixed student IDs and rejects unknown codes', () {
      expect(parseStudentIdFromQr('s-101', _sampleStudents), 's-101');
      expect(
        parseStudentIdFromQr('  PARENTLINK:STUDENT:s-102  ', _sampleStudents),
        's-102',
      );
      expect(parseStudentIdFromQr('unknown-id', _sampleStudents), isNull);
      expect(parseStudentIdFromQr('', _sampleStudents), isNull);
      expect(parseStudentIdFromQr(null, _sampleStudents), isNull);
    });
  });

  group('QrScannerScreen with fake CameraScannerService', () {
    Future<void> pumpScanner(
      WidgetTester tester, {
      required _FakeCameraScannerService fakeCamera,
      void Function(void Function(String) onDetect)? onPreviewReady,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            schoolDataSourceProvider.overrideWithValue(
              SchoolDataSourceKind.inMemory,
            ),
            studentsProvider.overrideWith(
              () => _FixedStudentsController(_sampleStudents),
            ),
            cameraScannerServiceProvider.overrideWithValue(fakeCamera),
            qrPreviewBuilderProvider.overrideWithValue(
              (context, onCodeDetected) {
                onPreviewReady?.call(onCodeDetected);
                return const ColoredBox(
                  key: Key('fake-camera-preview'),
                  color: Colors.black12,
                  child: Center(child: Text('Fake Camera Preview')),
                );
              },
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: QrScannerScreen())),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('records check-in when permission is granted and QR matches', (
      tester,
    ) async {
      final fakeCamera = _FakeCameraScannerService(
        CameraPermissionOutcome.granted,
      );
      void Function(String)? triggerScan;

      await pumpScanner(
        tester,
        fakeCamera: fakeCamera,
        onPreviewReady: (callback) => triggerScan = callback,
      );

      final container = ProviderScope.containerOf(
        tester.element(find.byType(QrScannerScreen)),
      );
      final beforeCount =
          (await container.read(schoolDataProvider.future)).checkInOut.length;

      await tester.tap(find.text('Enable camera'));
      await tester.pumpAndSettle();

      expect(fakeCamera.requestCalls, 1);
      expect(find.byKey(const Key('fake-camera-preview')), findsOneWidget);
      expect(
        find.text(cameraPermissionMessage(CameraPermissionOutcome.granted)),
        findsOneWidget,
      );

      triggerScan?.call('parentlink:student:s-102');
      await tester.pumpAndSettle();

      final afterCount =
          (await container.read(schoolDataProvider.future)).checkInOut.length;
      expect(afterCount, beforeCount + 1);
      expect(find.text('Check-in recorded for Dawit Tadesse.'), findsWidgets);

      // Switching to Check out allows scanning the same QR code again.
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check out'));
      await tester.pumpAndSettle();

      triggerScan?.call('parentlink:student:s-102');
      await tester.pumpAndSettle();

      final records =
          (await container.read(schoolDataProvider.future)).checkInOut;
      expect(records.length, beforeCount + 2);
      expect(records.last.checkedIn, isFalse);
      expect(find.text('Check-out recorded for Dawit Tadesse.'), findsWidgets);
    });

    testWidgets('shows feedback for unrecognized QR code', (tester) async {
      final fakeCamera = _FakeCameraScannerService(
        CameraPermissionOutcome.granted,
      );
      void Function(String)? triggerScan;

      await pumpScanner(
        tester,
        fakeCamera: fakeCamera,
        onPreviewReady: (callback) => triggerScan = callback,
      );

      await tester.tap(find.text('Enable camera'));
      await tester.pumpAndSettle();

      triggerScan?.call('bad-qr-999');
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Unrecognized QR code "bad-qr-999"'),
        findsOneWidget,
      );
    });

    testWidgets('denied outcome shows message and retries on tap', (
      tester,
    ) async {
      final fakeCamera = _FakeCameraScannerService(
        CameraPermissionOutcome.denied,
      );
      await pumpScanner(tester, fakeCamera: fakeCamera);

      await tester.tap(find.text('Enable camera'));
      await tester.pumpAndSettle();

      expect(
        find.text(cameraPermissionMessage(CameraPermissionOutcome.denied)),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);

      fakeCamera.outcome = CameraPermissionOutcome.granted;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(fakeCamera.requestCalls, 2);
      expect(find.byKey(const Key('fake-camera-preview')), findsOneWidget);
    });

    testWidgets(
      'permanentlyDenied outcome shows message, opens settings, and checks again',
      (tester) async {
        final fakeCamera = _FakeCameraScannerService(
          CameraPermissionOutcome.permanentlyDenied,
        );
        await pumpScanner(tester, fakeCamera: fakeCamera);

        await tester.tap(find.text('Enable camera'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            cameraPermissionMessage(CameraPermissionOutcome.permanentlyDenied),
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('Open settings'));
        await tester.pumpAndSettle();
        expect(fakeCamera.openSettingsCalls, 1);

        // Simulate user enabling camera in Settings and tapping "Check again".
        fakeCamera.outcome = CameraPermissionOutcome.granted;
        await tester.tap(find.text('Check again'));
        await tester.pumpAndSettle();
        expect(fakeCamera.requestCalls, 2);
        expect(find.byKey(const Key('fake-camera-preview')), findsOneWidget);
      },
    );

    testWidgets('restricted outcome shows specific message', (tester) async {
      final fakeCamera = _FakeCameraScannerService(
        CameraPermissionOutcome.restricted,
      );
      await pumpScanner(tester, fakeCamera: fakeCamera);

      await tester.tap(find.text('Enable camera'));
      await tester.pumpAndSettle();

      expect(
        find.text(cameraPermissionMessage(CameraPermissionOutcome.restricted)),
        findsOneWidget,
      );
    });

    testWidgets('limited outcome shows message, preview, and settings button', (
      tester,
    ) async {
      final fakeCamera = _FakeCameraScannerService(
        CameraPermissionOutcome.limited,
      );
      await pumpScanner(tester, fakeCamera: fakeCamera);

      await tester.tap(find.text('Enable camera'));
      await tester.pumpAndSettle();

      expect(
        find.text(cameraPermissionMessage(CameraPermissionOutcome.limited)),
        findsOneWidget,
      );
      expect(find.byKey(const Key('fake-camera-preview')), findsOneWidget);
      expect(find.text('Open settings'), findsOneWidget);
    });

    testWidgets('unavailable outcome shows message and allows manual fallback', (
      tester,
    ) async {
      final fakeCamera = _FakeCameraScannerService(
        CameraPermissionOutcome.unavailable,
      );
      await pumpScanner(tester, fakeCamera: fakeCamera);

      await tester.tap(find.text('Enable camera'));
      await tester.pumpAndSettle();

      expect(
        find.text(cameraPermissionMessage(CameraPermissionOutcome.unavailable)),
        findsOneWidget,
      );

      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Record scan'));
      await tester.pumpAndSettle();
      expect(find.text('Check-in record added.'), findsOneWidget);
    });
  });
}
