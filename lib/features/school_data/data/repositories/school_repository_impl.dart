// REST implementation of [SchoolRepository].
//
// The interface belongs to the domain and is shared with the in-memory
// implementation, so screens and providers do not know which one is active.
// Failures are passed up as [ApiException]; the provider layer turns them into
// the retry state on the parent screens.

import 'package:parentlink/features/school_data/domain/school_repository.dart';

import '../datasources/school_remote_datasource.dart';

class SchoolRepositoryImpl implements SchoolRepository {
  const SchoolRepositoryImpl(this._remote);

  final SchoolRemoteDataSource _remote;

  @override
  Future<SchoolData> loadInitialData() => _remote.fetchSchoolData();

  @override
  Future<void> save(SchoolData data) => _remote.saveSchoolData(data);
}
