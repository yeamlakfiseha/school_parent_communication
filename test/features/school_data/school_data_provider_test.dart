// Generated with Claude, reviewed by Tamirat Petros

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parentlink/features/school_data/data/local_school_repository.dart';
import 'package:parentlink/features/school_data/domain/school_record.dart';
import 'package:parentlink/features/school_data/domain/school_repository.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';

class MemorySchoolDataStore implements SchoolDataStore {
  String? value;
  bool failNextWrite = false;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw StateError('write failed');
    }
    this.value = value;
  }
}

class _ReadOnlySchoolRepository implements SchoolRepository {
  const _ReadOnlySchoolRepository(this.data);

  final SchoolData data;

  @override
  Future<SchoolData> loadInitialData() async => data;

  @override
  Future<void> save(SchoolData data) =>
      Future<void>.error(UnsupportedError('This source is read-only.'));
}

void main() {
  late ProviderContainer container;
  late MemorySchoolDataStore store;

  setUp(() async {
    store = MemorySchoolDataStore();
    container = ProviderContainer(
      overrides: [
        schoolRepositoryProvider.overrideWith(
          (ref) => LocalSchoolRepository(store: store),
        ),
      ],
    );
    await container.read(schoolDataProvider.future);
  });
  tearDown(() => container.dispose());

  test('loads and seeds school records when local storage is empty', () {
    final state = container.read(schoolDataProvider).requireValue;
    expect(state.attendance, isNotEmpty);
    expect(state.grades, isNotEmpty);
    expect(state.behaviorReports, isNotEmpty);
    expect(store.value, isNotNull);
  });

  test('teacher attendance changes are saved to the repository', () async {
    await container
        .read(schoolDataProvider.notifier)
        .setAttendance('s-101', AttendanceStatus.late);
    final today = DateTime.now();
    final todayRecords = container
        .read(schoolDataProvider)
        .requireValue
        .attendance
        .where(
          (item) =>
              item.studentId == 's-101' &&
              item.date.year == today.year &&
              item.date.month == today.month &&
              item.date.day == today.day,
        );
    expect(todayRecords, hasLength(1));
    expect(todayRecords.first.status, AttendanceStatus.late);
    expect(store.value, contains('"late"'));
  });

  test('teacher can add and persist a grade', () async {
    final before = container
        .read(schoolDataProvider)
        .requireValue
        .grades
        .length;
    await container
        .read(schoolDataProvider.notifier)
        .addGrade(studentId: 's-103', subject: 'Chemistry', score: 87);
    final grades = container.read(schoolDataProvider).requireValue.grades;
    expect(grades, hasLength(before + 1));
    expect(grades.last.subject, 'Chemistry');
    expect(grades.last.score, 87);
    expect(store.value, contains('Chemistry'));
  });

  test('teacher can add a behavior report', () async {
    final before = container
        .read(schoolDataProvider)
        .requireValue
        .behaviorReports
        .length;
    await container
        .read(schoolDataProvider.notifier)
        .addBehavior(
          studentId: 's-104',
          description: 'Shared class materials.',
          severity: BehaviorSeverity.low,
        );
    final reports = container
        .read(schoolDataProvider)
        .requireValue
        .behaviorReports;
    expect(reports, hasLength(before + 1));
    expect(reports.last.studentId, 's-104');
    expect(reports.last.description, 'Shared class materials.');
  });

  test('school leader can add an announcement to the feed', () async {
    final before = container
        .read(schoolDataProvider)
        .requireValue
        .announcements
        .length;
    await container
        .read(schoolDataProvider.notifier)
        .addAnnouncement(
          title: 'Reading day',
          message: 'Bring a favorite book.',
          kind: 'Event',
        );
    final announcements = container
        .read(schoolDataProvider)
        .requireValue
        .announcements;
    expect(announcements, hasLength(before + 1));
    expect(announcements.first.title, 'Reading day');
  });

  test('stored data is available from a new repository instance', () async {
    await container
        .read(schoolDataProvider.notifier)
        .addGrade(studentId: 's-101', subject: 'Physics', score: 91);

    final reopenedRepository = LocalSchoolRepository(store: store);
    final restored = await reopenedRepository.loadInitialData();

    expect(restored.grades.any((grade) => grade.subject == 'Physics'), isTrue);
    expect(restored.grades.last.score, 91);
  });

  test(
    'malformed or unknown stored data is surfaced as a format error',
    () async {
      store.value = '{"schemaVersion":2}';
      final repository = LocalSchoolRepository(store: store);
      await expectLater(repository.loadInitialData(), throwsFormatException);
    },
  );

  test(
    'a failed write throws without replacing data and a later save works',
    () async {
      final before = container.read(schoolDataProvider).requireValue;
      store.failNextWrite = true;

      await expectLater(
        container
            .read(schoolDataProvider.notifier)
            .addGrade(studentId: 's-101', subject: 'Physics', score: 91),
        throwsA(isA<StateError>()),
      );
      expect(
        container.read(schoolDataProvider).requireValue.grades,
        equals(before.grades),
      );

      await container
          .read(schoolDataProvider.notifier)
          .addGrade(studentId: 's-101', subject: 'Physics', score: 91);
      expect(
        container.read(schoolDataProvider).requireValue.grades,
        hasLength(before.grades.length + 1),
      );
    },
  );

  test('file store safely replaces an existing snapshot', () async {
    final directory = await Directory.systemTemp.createTemp(
      'school-data-store-test-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final fileStore = FileSchoolDataStore(directoryPath: directory.path);

    await fileStore.write('old snapshot');
    await fileStore.write('new snapshot');

    expect(await fileStore.read(), 'new snapshot');
    expect(
      await File('${directory.path}/school_data.json.tmp').exists(),
      isFalse,
    );
  });

  test('a fresh file store restores saved attendance and grades', () async {
    final directory = await Directory.systemTemp.createTemp(
      'school-data-restore-test-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final first = ProviderContainer(
      overrides: [
        schoolRepositoryProvider.overrideWith(
          (ref) => LocalSchoolRepository(
            store: FileSchoolDataStore(directoryPath: directory.path),
          ),
        ),
      ],
    );
    try {
      await first.read(schoolDataProvider.future);
      final writer = first.read(schoolDataProvider.notifier);
      await writer.setAttendance('s-101', AttendanceStatus.late);
      await writer.addGrade(
        studentId: 's-101',
        subject: 'Persistence check',
        score: 93,
      );
    } finally {
      first.dispose();
    }

    final reopened = LocalSchoolRepository(
      store: FileSchoolDataStore(directoryPath: directory.path),
    );
    final restored = await reopened.loadInitialData();
    expect(restored.grades.last.subject, 'Persistence check');
    expect(restored.grades.last.score, 93);
    expect(
      restored.attendance.any(
        (record) =>
            record.studentId == 's-101' &&
            record.status == AttendanceStatus.late,
      ),
      isTrue,
    );
  });

  test(
    'read-only repositories reject writes without replacing current data',
    () async {
      final data = container.read(schoolDataProvider).requireValue;
      final readOnlyContainer = ProviderContainer(
        overrides: [
          schoolRepositoryProvider.overrideWithValue(
            _ReadOnlySchoolRepository(data),
          ),
        ],
      );
      addTearDown(readOnlyContainer.dispose);
      await readOnlyContainer.read(schoolDataProvider.future);

      await expectLater(
        readOnlyContainer
            .read(schoolDataProvider.notifier)
            .addGrade(studentId: 's-101', subject: 'Physics', score: 91),
        throwsUnsupportedError,
      );
      expect(
        readOnlyContainer.read(schoolDataProvider).requireValue.grades,
        equals(data.grades),
      );
    },
  );
}
