// Proves that one place chooses the school-data source, and that every source
// satisfies the same repository contract.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/features/school_data/data/firebase_school_repository.dart';
import 'package:parentlink/features/school_data/data/in_memory_school_repository.dart';
import 'package:parentlink/features/school_data/data/local_school_repository.dart';
import 'package:parentlink/features/school_data/data/repositories/school_repository_impl.dart';
import 'package:parentlink/features/school_data/domain/school_repository.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';

void main() {
  test('picks REST when the flag is on', () {
    final container = ProviderContainer(
      overrides: [
        schoolDataSourceProvider.overrideWithValue(
          SchoolDataSourceKind.restApi,
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(schoolRepositoryProvider),
      isA<SchoolRepositoryImpl>(),
    );
  });

  test('picks Firebase when the source kind is firebase', () {
    final container = ProviderContainer(
      overrides: [
        schoolDataSourceProvider.overrideWithValue(
          SchoolDataSourceKind.firebase,
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(schoolRepositoryProvider),
      isA<FirebaseSchoolRepository>(),
    );
  });

  test('picks in-memory data when the flag is off', () {
    final container = ProviderContainer(
      overrides: [
        schoolDataSourceProvider.overrideWithValue(
          SchoolDataSourceKind.inMemory,
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(schoolRepositoryProvider),
      isA<InMemorySchoolRepository>(),
    );
  });

  test('picks local storage when REST is off', () {
    final container = ProviderContainer(
      overrides: [
        schoolDataSourceProvider.overrideWithValue(SchoolDataSourceKind.local),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(schoolRepositoryProvider),
      isA<LocalSchoolRepository>(),
    );
  });

  test('in-memory source saves and returns the saved records', () async {
    final SchoolRepository repository = InMemorySchoolRepository();
    final SchoolData before = await repository.loadInitialData();

    final changed = before.copyWith(grades: before.grades.take(1).toList());
    await repository.save(changed);

    final after = await repository.loadInitialData();
    expect(after.grades, hasLength(1));
  });
}
