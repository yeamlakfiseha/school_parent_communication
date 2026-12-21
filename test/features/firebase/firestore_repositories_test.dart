import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/firebase/firebase_failure.dart';
import 'package:parentlink/core/firebase/firestore_collections.dart';
import 'package:parentlink/features/messaging/data/firebase_messaging_repository.dart';
import 'package:parentlink/features/messaging/data/firestore_messaging_datasource.dart';
import 'package:parentlink/features/school_data/data/firebase_school_repository.dart';
import 'package:parentlink/features/school_data/data/firestore_school_datasource.dart';
import 'package:parentlink/features/school_data/domain/school_record.dart';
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

    test('decodes Timestamp fields and saves records across collections', () async {
      final firestore = FakeFirebaseFirestore();
      final now = DateTime.utc(2026, 12, 20, 8, 30);

      await firestore.collection(FirestoreCollections.attendance).doc('a1').set({
        'id': 'a1',
        'studentId': 's1',
        'date': Timestamp.fromDate(now),
        'status': 'present',
        'recordedBy': 'Ms. Selam',
      });
      await firestore.collection(FirestoreCollections.schedule).doc('sch1').set({
        'id': 'sch1',
        'title': 'Mathematics',
        'startDate': Timestamp.fromDate(now),
        'endDate': Timestamp.fromDate(now.add(const Duration(hours: 1))),
        'description': 'Room 101',
      });

      final repo = FirebaseSchoolRepository(
        dataSource: FirestoreSchoolDataSource(firestore: firestore),
      );

      await repo.saveGrade(
        GradeRecord(
          id: 'g1',
          studentId: 's1',
          subject: 'Science',
          score: 92,
          term: 'Term 1',
          date: now,
          recordedBy: 'Ms. Selam',
        ),
      );
      await repo.saveAnnouncement(
        SchoolAnnouncement(
          id: 'n1',
          title: 'PTA Meeting',
          message: 'Friday at 3:00 PM',
          kind: 'Event',
          date: now,
          createdBy: 'Principal',
        ),
      );

      final loaded = await repo.loadInitialData();
      expect(loaded.attendance, hasLength(1));
      expect(loaded.attendance.first.status, AttendanceStatus.present);
      expect(loaded.grades, hasLength(1));
      expect(loaded.grades.first.score, 92);
      expect(loaded.announcements, hasLength(1));
      expect(loaded.schedule, hasLength(1));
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

  group('FirebaseMessagingRepository', () {
    test('sends, fetches, and marks conversation messages as read', () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.collection(FirestoreCollections.users).doc('p1').set({
        'id': 'p1',
        'name': 'Abebe Bikila',
        'email': 'parent@parentlink.test',
        'role': 'parent',
      });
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
            'teacherId': 't1',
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

      var threads = await repo.getConversationsForUser('t1');
      expect(threads, hasLength(1));
      expect(threads.first.unreadCountFor('t1'), 1);

      await repo.markAsRead(conversationId: 'c1', readerId: 't1');
      threads = await repo.getConversationsForUser('t1');
      expect(threads.first.unreadCountFor('t1'), 0);
    });
  });

  group('mapFirebaseException', () {
    test('maps permission-denied and unavailable codes', () {
      expect(
        mapFirebaseException(
          FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
        ).kind,
        FirebaseFailureKind.permissionDenied,
      );
      expect(
        mapFirebaseException(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
        ).canRetry,
        isTrue,
      );
    });
  });
}
