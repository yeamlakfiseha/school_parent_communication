import 'package:firebase_core/firebase_core.dart';

import '../../../core/firebase/firebase_failure.dart';
import '../domain/school_record.dart';
import '../domain/school_repository.dart';
import 'firestore_school_datasource.dart';

/// Firestore-backed implementation of [SchoolRepository].
class FirebaseSchoolRepository implements SchoolRepository {
  FirebaseSchoolRepository({FirestoreSchoolDataSource? dataSource})
    : _dataSource = dataSource ?? FirestoreSchoolDataSource();

  final FirestoreSchoolDataSource _dataSource;

  @override
  Future<SchoolData> loadInitialData() => _run(() => _dataSource.fetchAll());

  Future<void> saveAttendance(AttendanceRecord record) =>
      _run(() => _dataSource.saveAttendance(record));

  Future<void> saveGrade(GradeRecord record) =>
      _run(() => _dataSource.saveGrade(record));

  Future<void> saveBehaviorReport(BehaviorReport report) =>
      _run(() => _dataSource.saveBehaviorReport(report));

  Future<void> saveCheckInOut(CheckInOutRecord record) =>
      _run(() => _dataSource.saveCheckInOut(record));

  Future<void> saveAnnouncement(SchoolAnnouncement announcement) =>
      _run(() => _dataSource.saveAnnouncement(announcement));

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (error) {
      throw mapFirebaseException(error);
    } on FormatException catch (error) {
      throw FirebaseFailure(
        FirebaseFailureKind.invalidData,
        'Invalid school record data: ${error.message}',
      );
    } on TypeError {
      throw const FirebaseFailure(
        FirebaseFailureKind.invalidData,
        'Invalid school record format received from Firestore.',
      );
    }
  }
}
