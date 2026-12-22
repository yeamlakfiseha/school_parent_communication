// Generated with Antigravity (Gemini 4 Hydrogen (High)), reviewed by Tamirat Petros

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/firebase_student_repository.dart';
import '../data/in_memory_student_repository.dart';
import '../domain/student.dart';
import '../domain/student_repository.dart';

final studentRepositoryProvider = Provider<StudentRepository>(
  (ref) => ref.watch(useFirebaseProvider)
      ? FirebaseStudentRepository()
      : InMemoryStudentRepository(),
);

final studentsProvider =
    AsyncNotifierProvider<StudentsController, List<Student>>(
      StudentsController.new,
    );

class StudentsController extends AsyncNotifier<List<Student>> {
  @override
  Future<List<Student>> build() =>
      ref.read(studentRepositoryProvider).getStudents();
}
