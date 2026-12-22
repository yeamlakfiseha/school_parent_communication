import 'package:firebase_core/firebase_core.dart';

import '../../../core/firebase/firebase_failure.dart';
import '../domain/student.dart';
import '../domain/student_repository.dart';
import 'firestore_student_datasource.dart';

/// Firestore-backed implementation of [StudentRepository].
class FirebaseStudentRepository implements StudentRepository {
  FirebaseStudentRepository({FirestoreStudentDataSource? dataSource})
    : _dataSource = dataSource ?? FirestoreStudentDataSource();

  final FirestoreStudentDataSource _dataSource;

  @override
  Future<List<Student>> getStudents() => _run(() => _dataSource.fetchStudents());

  Future<List<Student>> getStudentsForParent(String parentId) =>
      _run(() => _dataSource.fetchStudentsForParent(parentId));

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (error) {
      throw mapFirebaseException(error);
    } on FormatException catch (error) {
      throw FirebaseFailure(
        FirebaseFailureKind.invalidData,
        'Invalid student data: ${error.message}',
      );
    } on TypeError {
      throw const FirebaseFailure(
        FirebaseFailureKind.invalidData,
        'Invalid student format received from Firestore.',
      );
    }
  }
}
