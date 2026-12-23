import 'package:firebase_core/firebase_core.dart';

import '../../../core/firebase/firebase_failure.dart';
import '../../auth/domain/user.dart';
import '../domain/school_record.dart';
import '../domain/school_repository.dart';
import 'firestore_school_datasource.dart';

/// Firestore-backed implementation of [SchoolRepository].
class FirebaseSchoolRepository implements SchoolRepository {
  FirebaseSchoolRepository({
    FirestoreSchoolDataSource? dataSource,
    User? Function()? currentUser,
  }) : _dataSource = dataSource ?? FirestoreSchoolDataSource(),
       _currentUser = currentUser;

  final FirestoreSchoolDataSource _dataSource;
  final User? Function()? _currentUser;

  /// What Firestore held at the last load or save.
  SchoolData? _stored;

  @override
  Future<SchoolData> loadInitialData() => _run(
    () async =>
        _stored = await _dataSource.fetchForUser(user: _currentUser?.call()),
  );

  @override
  Future<void> save(SchoolData data) => _run(() async {
    final stored = _stored;
    if (stored == null) {
      await _dataSource.saveAll(data);
    } else {
      await _dataSource.saveChanges(stored, data);
    }
    _stored = data;
  });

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
