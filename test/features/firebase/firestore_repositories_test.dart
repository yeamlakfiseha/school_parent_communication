import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/firebase/firebase_failure.dart';
import 'package:parentlink/core/firebase/firestore_collections.dart';
import 'package:parentlink/features/auth/domain/user.dart';
import 'package:parentlink/features/auth/presentation/auth_controller.dart';
import 'package:parentlink/features/messaging/data/firebase_messaging_repository.dart';
import 'package:parentlink/features/messaging/data/firestore_messaging_datasource.dart';
import 'package:parentlink/features/messaging/presentation/messaging_controller.dart';
import 'package:parentlink/features/school_data/data/firebase_school_repository.dart';
import 'package:parentlink/features/school_data/data/firestore_school_datasource.dart';
import 'package:parentlink/features/school_data/domain/school_record.dart';
import 'package:parentlink/features/school_data/domain/school_repository.dart';
import 'package:parentlink/features/students/data/firebase_student_repository.dart';
import 'package:parentlink/features/students/data/firestore_student_datasource.dart';

void main() {
  group('FirebaseSchoolRepository', () {
    test('returns empty lists when Firestore collections are empty', () async {
      final firestore = FakeFirebaseFirestore();
      final repo = FirebaseSchoolRepository(
        dataSource: FirestoreSchoolDataSource(firestore: firestore),
      );

      final data = await repo.loadInitialData();
      expect(data.attendance, isEmpty);
      expect(data.grades, isEmpty);
      expect(data.behaviorReports, isEmpty);
      expect(data.checkInOut, isEmpty);
      expect(data.announcements, isEmpty);
      expect(data.schedule, isEmpty);
    });

    test('scopes queries to linked students when signed in as a parent', () async {
      final firestore = FakeFirebaseFirestore();
      final now = DateTime.utc(2026, 12, 20, 8, 30);

      await firestore.collection(FirestoreCollections.students).doc('s1').set({
        'id': 's1',
        'name': 'Hanna Abebe',
        'grade': 'Grade 5',
        'section': 'A',
        'parentIds': ['parent-1'],
      });
      await firestore.collection(FirestoreCollections.students).doc('s2').set({
        'id': 's2',
        'name': 'Other Student',
        'grade': 'Grade 6',
        'section': 'B',
        'parentIds': ['parent-2'],
      });
      await firestore.collection(FirestoreCollections.grades).doc('g1').set({
        'id': 'g1',
        'studentId': 's1',
        'subject': 'Math',
        'score': 94,
        'term': 'Term 1',
        'date': Timestamp.fromDate(now),
        'recordedBy': 'Ms. Selam',
      });
      await firestore.collection(FirestoreCollections.grades).doc('g2').set({
        'id': 'g2',
        'studentId': 's2',
        'subject': 'Math',
        'score': 70,
        'term': 'Term 1',
        'date': Timestamp.fromDate(now),
        'recordedBy': 'Ms. Selam',
      });
      await firestore
          .collection(FirestoreCollections.announcements)
          .doc('n1')
          .set({
            'id': 'n1',
            'title': 'School Fair',
            'message': 'Next Friday',
            'kind': 'Event',
            'date': Timestamp.fromDate(now),
            'createdBy': 'Principal',
          });

      const parentUser = User(
        id: 'parent-1',
        name: 'Abebe',
        email: 'parent@parentlink.test',
        role: UserRole.parent,
      );
      final repo = FirebaseSchoolRepository(
        dataSource: FirestoreSchoolDataSource(firestore: firestore),
        currentUser: () => parentUser,
      );

      final loaded = await repo.loadInitialData();
      expect(loaded.grades.map((g) => g.studentId), ['s1']);
      expect(loaded.announcements, hasLength(1));
    });

    test('implements SchoolRepository.save() across collections', () async {
      final firestore = FakeFirebaseFirestore();
      final now = DateTime.utc(2026, 12, 20, 8, 30);
      final SchoolRepository repo = FirebaseSchoolRepository(
        dataSource: FirestoreSchoolDataSource(firestore: firestore),
      );

      await repo.save(
        SchoolData(
          attendance: [
            AttendanceRecord(
              id: 'a1',
              studentId: 's1',
              date: now,
              status: AttendanceStatus.present,
              recordedBy: 'Ms. Selam',
            ),
          ],
          grades: [
            GradeRecord(
              id: 'g1',
              studentId: 's1',
              subject: 'Science',
              score: 92,
              term: 'Term 1',
              date: now,
              recordedBy: 'Ms. Selam',
            ),
          ],
          behaviorReports: const [],
          checkInOut: const [],
          announcements: [
            SchoolAnnouncement(
              id: 'n1',
              title: 'PTA Meeting',
              message: 'Friday at 3:00 PM',
              kind: 'Event',
              date: now,
              createdBy: 'Principal',
            ),
          ],
          schedule: [
            ScheduleItem(
              id: 'sch1',
              title: 'Mathematics',
              startDate: now,
              endDate: now.add(const Duration(hours: 1)),
              description: 'Room 101',
            ),
          ],
        ),
      );

      final loaded = await repo.loadInitialData();
      expect(loaded.attendance, hasLength(1));
      expect(loaded.grades, hasLength(1));
      expect(loaded.announcements, hasLength(1));
      expect(loaded.schedule, hasLength(1));
    });

    test('save() writes only changed records and removes replaced ones', () async {
      final firestore = FakeFirebaseFirestore();
      final now = DateTime.utc(2026, 12, 20, 8, 30);
      await firestore
          .collection(FirestoreCollections.announcements)
          .doc('n1')
          .set({
            'title': 'PTA Meeting',
            'message': 'Friday',
            'kind': 'Event',
            'date': Timestamp.fromDate(now),
            'createdBy': 'Principal',
          });
      await firestore.collection(FirestoreCollections.attendance).doc('a1').set({
        'studentId': 's1',
        'date': Timestamp.fromDate(now),
        'status': 'present',
        'recordedBy': 'Ms. Selam',
      });
      final repo = FirebaseSchoolRepository(
        dataSource: FirestoreSchoolDataSource(firestore: firestore),
      );
      final loaded = await repo.loadInitialData();

      await repo.save(
        loaded.copyWith(
          attendance: [
            AttendanceRecord(
              id: 'a2',
              studentId: 's1',
              date: now,
              status: AttendanceStatus.absent,
              recordedBy: 'Ms. Selam',
            ),
          ],
        ),
      );

      final attendance = await firestore
          .collection(FirestoreCollections.attendance)
          .get();
      expect(attendance.docs.map((d) => d.id), ['a2']);
      // A rewrite would have turned the Timestamp into a string.
      final announcement = await firestore
          .collection(FirestoreCollections.announcements)
          .doc('n1')
          .get();
      expect(announcement.data()!['date'], isA<Timestamp>());
    });

    test('maps invalid Firestore document data to FirebaseFailure', () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.collection(FirestoreCollections.attendance).doc('bad').set({
        'id': 'bad',
        'studentId': 's1',
        'date': 12345,
        'status': 'present',
        'recordedBy': 'Ms. Selam',
      });

      final repo = FirebaseSchoolRepository(
        dataSource: FirestoreSchoolDataSource(firestore: firestore),
      );

      await expectLater(
        repo.loadInitialData(),
        throwsA(
          isA<FirebaseFailure>().having(
            (e) => e.kind,
            'kind',
            FirebaseFailureKind.invalidData,
          ),
        ),
      );
    });

    test('maps denied writes and unavailable Firestore failures', () async {
      final failingSource = _ThrowingSchoolDataSource(
        FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        ),
      );
      final deniedRepo = FirebaseSchoolRepository(dataSource: failingSource);

      await expectLater(
        deniedRepo.saveGrade(
          GradeRecord(
            id: 'g1',
            studentId: 's1',
            subject: 'Math',
            score: 90,
            term: 'Term 1',
            date: DateTime.utc(2026, 12, 20),
            recordedBy: 'Ms. Selam',
          ),
        ),
        throwsA(
          isA<FirebaseFailure>().having(
            (e) => e.kind,
            'kind',
            FirebaseFailureKind.permissionDenied,
          ),
        ),
      );

      final unavailableRepo = FirebaseSchoolRepository(
        dataSource: _ThrowingSchoolDataSource(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'unavailable',
          ),
        ),
      );

      await expectLater(
        unavailableRepo.loadInitialData(),
        throwsA(
          isA<FirebaseFailure>()
              .having((e) => e.kind, 'kind', FirebaseFailureKind.unavailable)
              .having((e) => e.canRetry, 'canRetry', isTrue),
        ),
      );
    });
  });

  group('FirebaseStudentRepository', () {
    test('loads all students and filters by parentId', () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.collection(FirestoreCollections.students).doc('s1').set({
        'id': 's1',
        'name': 'Hanna Abebe',
        'grade': 'Grade 5',
        'section': 'A',
        'parentIds': ['p1'],
      });
      await firestore.collection(FirestoreCollections.students).doc('s2').set({
        'id': 's2',
        'name': 'Dawit Tadesse',
        'grade': 'Grade 6',
        'section': 'B',
        'parentIds': ['p2'],
      });

      final repo = FirebaseStudentRepository(
        dataSource: FirestoreStudentDataSource(firestore: firestore),
      );

      final all = await repo.getStudents();
      final p1Kids = await repo.getStudentsForParent('p1');
      expect(all, hasLength(2));
      expect(p1Kids.map((s) => s.id), ['s1']);
    });
  });

  group('FirebaseMessagingRepository & MessagingController wiring', () {
    test('loads conversations without reading counterpart /users doc', () async {
      final firestore = FakeFirebaseFirestore();
      // Only teacher's own /users doc exists; parent's /users doc is NOT read.
      await firestore.collection(FirestoreCollections.users).doc('t1').set({
        'id': 't1',
        'name': 'Ms. Selam',
        'email': 'teacher@parentlink.test',
        'role': 'teacher',
      });
      await firestore
          .collection(FirestoreCollections.conversations)
          .doc('c1')
          .set({
            'parentId': 'p1',
            'parentName': 'Abebe Bikila',
            'parentEmail': 'parent@parentlink.test',
            'teacherId': 't1',
            'teacherName': 'Ms. Selam',
            'teacherEmail': 'teacher@parentlink.test',
            'studentId': 's1',
            'studentName': 'Hanna Abebe',
          });

      final repo = FirebaseMessagingRepository(
        dataSource: FirestoreMessagingDataSource(firestore: firestore),
      );

      await repo.sendMessage(
        conversationId: 'c1',
        senderId: 'p1',
        receiverId: 't1',
        content: 'Hello teacher!',
      );

      final container = ProviderContainer(
        overrides: [
          useFirebaseProvider.overrideWithValue(true),
          currentMessagingUserIdProvider.overrideWithValue('t1'),
          firebaseMessagingRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      container.read(messagingControllerProvider);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      final threads = container.read(messagingControllerProvider);
      expect(threads, hasLength(1));
      expect(threads.first.parent.name, 'Abebe Bikila');
      expect(threads.first.unreadCountFor('t1'), 1);

      container.read(messagingControllerProvider.notifier).markAsRead('c1');
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(messagingControllerProvider).first.unreadCountFor('t1'),
        0,
      );
    });
  });
}

class _ThrowingSchoolDataSource extends FirestoreSchoolDataSource {
  _ThrowingSchoolDataSource(this.error)
    : super(firestore: FakeFirebaseFirestore());

  final FirebaseException error;

  @override
  Future<SchoolData> fetchForUser({User? user}) async => throw error;

  @override
  Future<void> saveGrade(GradeRecord record) async => throw error;
}
