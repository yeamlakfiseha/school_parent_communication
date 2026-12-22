import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'school_data_store_contract.dart';

/// Stores a snapshot using a same-directory temporary file and rename.
class FileSchoolDataStore implements SchoolDataStore {
  FileSchoolDataStore({String? directoryPath}) : _directoryPath = directoryPath;

  static const _fileName = 'school_data.json';
  final String? _directoryPath;

  Future<File> get _file async {
    final path =
        _directoryPath ?? (await getApplicationSupportDirectory()).path;
    return File('$path/$_fileName');
  }

  @override
  Future<String?> read() async {
    final file = await _file;
    if (!await file.exists()) return null;
    return file.readAsString();
  }

  @override
  Future<void> write(String value) async {
    final file = await _file;
    await file.parent.create(recursive: true);
    final temporary = File('${file.path}.tmp');
    try {
      await temporary.writeAsString(value, flush: true);
      await temporary.rename(file.path);
    } catch (_) {
      if (await temporary.exists()) await temporary.delete();
      rethrow;
    }
  }
}
