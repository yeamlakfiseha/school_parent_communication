import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firestore_collections.dart';
import '../domain/school_record.dart';
import '../domain/school_repository.dart';

/// Reads and writes school records in Cloud Firestore collections.
class FirestoreSchoolDataSource {
  FirestoreSchoolDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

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
