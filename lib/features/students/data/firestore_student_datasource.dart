import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firestore_collections.dart';
import '../../students/domain/student.dart';

/// Reads and queries student documents from Cloud Firestore.
class FirestoreStudentDataSource {
  FirestoreStudentDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<List<Student>> fetchStudents() async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.students)
        .get();
    return snapshot.docs
        .map(
          (doc) => Student.fromJson(
            normalizeFirestoreDoc(
              doc.id,
              doc.data(),
              timestampFields: const [],
            ),
          ),
        )
        .toList(growable: false);
  }

  Future<List<Student>> fetchStudentsForParent(String parentId) async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.students)
        .where('parentIds', arrayContains: parentId)
        .get();
    return snapshot.docs
        .map(
          (doc) => Student.fromJson(
            normalizeFirestoreDoc(
              doc.id,
              doc.data(),
              timestampFields: const [],
            ),
          ),
        )
        .toList(growable: false);
  }
}
