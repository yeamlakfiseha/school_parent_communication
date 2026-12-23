import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firestore_collections.dart';
import '../../auth/domain/user.dart';
import '../domain/school_record.dart';
import '../domain/school_repository.dart';

/// Reads and writes school records in Cloud Firestore collections.
class FirestoreSchoolDataSource {
  FirestoreSchoolDataSource({FirebaseFirestore? firestore})
    : _injectedFirestore = firestore;

  final FirebaseFirestore? _injectedFirestore;
  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;
  static const int _whereInLimit = 30;
  static const int _batchLimit = 450;

  /// Loads school records scoped to [user]'s role so Firestore security rules
  /// are satisfied (parents only query records for their linked students).
  Future<SchoolData> fetchForUser({User? user}) async {
    if (user != null && user.role == UserRole.parent) {
      final linkedStudentIds = await _fetchLinkedStudentIds(user.id);
      final results = await Future.wait([
        _fetchByStudentIds(
          FirestoreCollections.attendance,
          linkedStudentIds,
          AttendanceRecord.fromJson,
        ),
        _fetchByStudentIds(
          FirestoreCollections.grades,
          linkedStudentIds,
          GradeRecord.fromJson,
        ),
        _fetchByStudentIds(
          FirestoreCollections.behaviorReports,
          linkedStudentIds,
          BehaviorReport.fromJson,
        ),
        _fetchByStudentIds(
          FirestoreCollections.checkInOut,
          linkedStudentIds,
          CheckInOutRecord.fromJson,
          timestampFields: const ['time'],
        ),
        _fetchCollection(
          FirestoreCollections.announcements,
          SchoolAnnouncement.fromJson,
        ),
        _fetchCollection(
          FirestoreCollections.schedule,
          ScheduleItem.fromJson,
          timestampFields: const ['startDate', 'endDate'],
        ),
      ]);

      return SchoolData(
        attendance: results[0] as List<AttendanceRecord>,
        grades: results[1] as List<GradeRecord>,
        behaviorReports: results[2] as List<BehaviorReport>,
        checkInOut: results[3] as List<CheckInOutRecord>,
        announcements: results[4] as List<SchoolAnnouncement>,
        schedule: results[5] as List<ScheduleItem>,
      );
    }

    return fetchAll();
  }

  Future<SchoolData> fetchAll() async {
    final results = await Future.wait([
      _fetchCollection(
        FirestoreCollections.attendance,
        AttendanceRecord.fromJson,
      ),
      _fetchCollection(FirestoreCollections.grades, GradeRecord.fromJson),
      _fetchCollection(
        FirestoreCollections.behaviorReports,
        BehaviorReport.fromJson,
      ),
      _fetchCollection(
        FirestoreCollections.checkInOut,
        CheckInOutRecord.fromJson,
        timestampFields: const ['time'],
      ),
      _fetchCollection(
        FirestoreCollections.announcements,
        SchoolAnnouncement.fromJson,
      ),
      _fetchCollection(
        FirestoreCollections.schedule,
        ScheduleItem.fromJson,
        timestampFields: const ['startDate', 'endDate'],
      ),
    ]);

    return SchoolData(
      attendance: results[0] as List<AttendanceRecord>,
      grades: results[1] as List<GradeRecord>,
      behaviorReports: results[2] as List<BehaviorReport>,
      checkInOut: results[3] as List<CheckInOutRecord>,
      announcements: results[4] as List<SchoolAnnouncement>,
      schedule: results[5] as List<ScheduleItem>,
    );
  }

  Future<void> saveAll(SchoolData data) async {
    final writes = <({String collection, String id, Map<String, dynamic> json})>[
      for (final r in data.attendance)
        (collection: FirestoreCollections.attendance, id: r.id, json: r.toJson()),
      for (final r in data.grades)
        (collection: FirestoreCollections.grades, id: r.id, json: r.toJson()),
      for (final r in data.behaviorReports)
        (
          collection: FirestoreCollections.behaviorReports,
          id: r.id,
          json: r.toJson(),
        ),
      for (final r in data.checkInOut)
        (collection: FirestoreCollections.checkInOut, id: r.id, json: r.toJson()),
      for (final r in data.announcements)
        (
          collection: FirestoreCollections.announcements,
          id: r.id,
          json: r.toJson(),
        ),
      for (final r in data.schedule)
        (collection: FirestoreCollections.schedule, id: r.id, json: r.toJson()),
    ];

    for (var i = 0; i < writes.length; i += _batchLimit) {
      final batch = _firestore.batch();
      final end = (i + _batchLimit < writes.length) ? i + _batchLimit : writes.length;
      for (var j = i; j < end; j++) {
        final entry = writes[j];
        batch.set(
          _firestore.collection(entry.collection).doc(entry.id),
          entry.json,
        );
      }
      await batch.commit();
    }
  }

  /// Writes only what differs between [previous] and [next], so a user never
  /// rewrites records that the security rules do not let them write.
  Future<void> saveChanges(SchoolData previous, SchoolData next) async {
    final batch = _firestore.batch();
    var count = 0;

    void diff<T>(
      String collection,
      List<T> before,
      List<T> after,
      String Function(T) idOf,
      Map<String, dynamic> Function(T) toJson,
    ) {
      final old = {for (final r in before) idOf(r): r};
      final target = _firestore.collection(collection);
      for (final r in after) {
        if (old.remove(idOf(r)) != r) {
          batch.set(target.doc(idOf(r)), toJson(r));
          count++;
        }
      }
      for (final id in old.keys) {
        batch.delete(target.doc(id));
        count++;
      }
    }

    diff<AttendanceRecord>(FirestoreCollections.attendance, previous.attendance,
        next.attendance, (r) => r.id, (r) => r.toJson());
    diff<GradeRecord>(FirestoreCollections.grades, previous.grades,
        next.grades, (r) => r.id, (r) => r.toJson());
    diff<BehaviorReport>(FirestoreCollections.behaviorReports,
        previous.behaviorReports, next.behaviorReports, (r) => r.id,
        (r) => r.toJson());
    diff<CheckInOutRecord>(FirestoreCollections.checkInOut, previous.checkInOut,
        next.checkInOut, (r) => r.id, (r) => r.toJson());
    diff<SchoolAnnouncement>(FirestoreCollections.announcements,
        previous.announcements, next.announcements, (r) => r.id,
        (r) => r.toJson());
    diff<ScheduleItem>(FirestoreCollections.schedule, previous.schedule,
        next.schedule, (r) => r.id, (r) => r.toJson());

    if (count > 0) await batch.commit();
  }

  Future<void> saveAttendance(AttendanceRecord record) => _firestore
      .collection(FirestoreCollections.attendance)
      .doc(record.id)
      .set(record.toJson());

  Future<void> saveGrade(GradeRecord record) => _firestore
      .collection(FirestoreCollections.grades)
      .doc(record.id)
      .set(record.toJson());

  Future<void> saveBehaviorReport(BehaviorReport report) => _firestore
      .collection(FirestoreCollections.behaviorReports)
      .doc(report.id)
      .set(report.toJson());

  Future<void> saveCheckInOut(CheckInOutRecord record) => _firestore
      .collection(FirestoreCollections.checkInOut)
      .doc(record.id)
      .set(record.toJson());

  Future<void> saveAnnouncement(SchoolAnnouncement announcement) => _firestore
      .collection(FirestoreCollections.announcements)
      .doc(announcement.id)
      .set(announcement.toJson());

  Future<List<String>> _fetchLinkedStudentIds(String parentId) async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.students)
        .where('parentIds', arrayContains: parentId)
        .get();
    return snapshot.docs.map((doc) => doc.id).toList(growable: false);
  }

  Future<List<T>> _fetchByStudentIds<T>(
    String collection,
    List<String> studentIds,
    T Function(Map<String, dynamic>) fromJson, {
    List<String> timestampFields = const ['date'],
  }) async {
    if (studentIds.isEmpty) return const [];
    final records = <T>[];
    for (var i = 0; i < studentIds.length; i += _whereInLimit) {
      final chunk = studentIds.sublist(
        i,
        i + _whereInLimit < studentIds.length ? i + _whereInLimit : studentIds.length,
      );
      final snapshot = await _firestore
          .collection(collection)
          .where('studentId', whereIn: chunk)
          .get();
      for (final doc in snapshot.docs) {
        records.add(
          fromJson(
            normalizeFirestoreDoc(
              doc.id,
              doc.data(),
              timestampFields: timestampFields,
            ),
          ),
        );
      }
    }
    return records;
  }

  Future<List<T>> _fetchCollection<T>(
    String collection,
    T Function(Map<String, dynamic>) fromJson, {
    List<String> timestampFields = const ['date'],
  }) async {
    final snapshot = await _firestore.collection(collection).get();
    return snapshot.docs
        .map(
          (doc) => fromJson(
            normalizeFirestoreDoc(
              doc.id,
              doc.data(),
              timestampFields: timestampFields,
            ),
          ),
        )
        .toList(growable: false);
  }
}
