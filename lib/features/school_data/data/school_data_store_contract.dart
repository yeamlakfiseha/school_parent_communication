/// Storage boundary used by [LocalSchoolRepository].
abstract interface class SchoolDataStore {
  Future<String?> read();

  Future<void> write(String value);
}
