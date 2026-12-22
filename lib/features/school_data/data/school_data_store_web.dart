import 'package:web/web.dart' as web;

import 'school_data_store_contract.dart';

/// Stores snapshots in browser local storage on web builds.
class FileSchoolDataStore implements SchoolDataStore {
  const FileSchoolDataStore({String? directoryPath});

  static const _key = 'school_data.json';

  @override
  Future<String?> read() async => web.window.localStorage.getItem(_key);

  @override
  Future<void> write(String value) async {
    web.window.localStorage.setItem(_key, value);
  }
}
