import 'school_data_store_contract.dart';

/// Storage fallback for platforms without a supported local implementation.
class FileSchoolDataStore implements SchoolDataStore {
  const FileSchoolDataStore({String? directoryPath});

  @override
  Future<String?> read() =>
      Future<String?>.error(UnsupportedError('Local storage is unavailable.'));

  @override
  Future<void> write(String value) =>
      Future<void>.error(UnsupportedError('Local storage is unavailable.'));
}
