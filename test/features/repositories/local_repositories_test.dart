import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/features/auth/data/in_memory_auth_repository.dart';
import 'package:parentlink/features/auth/domain/user.dart';
import 'package:parentlink/features/students/data/in_memory_student_repository.dart';

void main() {
  test('local sign-in normalizes email and assigns the demo role', () async {
    final repository = InMemoryAuthRepository();
    expect(await repository.signIn(email: '', password: 'demo'), isNull);
    expect(
      await repository.signIn(email: 'teacher@example.test', password: ''),
      isNull,
    );
    final user = await repository.signIn(
      email: ' Teacher@Example.Test ',
      password: 'demo',
    );
    expect(user?.id, 'teacher@example.test');
    expect(user?.role, UserRole.teacher);
    await repository.signOut();
  });

  test('local student results cannot mutate repository data', () async {
    final repository = InMemoryStudentRepository();
    final students = await repository.getStudents();
    expect(students, isNotEmpty);
    expect(() => students.clear(), throwsUnsupportedError);
    expect(await repository.getStudents(), hasLength(students.length));
  });
}
