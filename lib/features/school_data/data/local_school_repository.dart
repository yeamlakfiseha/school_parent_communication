import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../domain/school_record.dart';
import '../domain/school_repository.dart';
import 'in_memory_school_repository.dart';

/// Small storage boundary so repository behavior can be tested without a
/// device filesystem.
abstract interface class SchoolDataStore {
  Future<String?> read();

  Future<void> write(String value);
}

/// Stores the school's current data snapshot in the app support directory.
class FileSchoolDataStore implements SchoolDataStore {
  static const _fileName = 'school_data.json';

  Future<String> get _filePath async {
    final directory = await getApplicationSupportDirectory();
    return '${directory.path}/$_fileName';
  }

  @override
  Future<String?> read() async {
    final file = File(await _filePath);
    if (!await file.exists()) return null;
    return file.readAsString();
  }

  @override
  Future<void> write(String value) async {
    final file = File(await _filePath);
    await file.parent.create(recursive: true);
    await file.writeAsString(value, flush: true);
  }
}

/// School repository that restores and saves records from local JSON storage.
class LocalSchoolRepository implements SchoolRepository {
  LocalSchoolRepository({
    required SchoolDataStore store,
    SchoolRepository? seedRepository,
  }) : _store = store,
       _seedRepository = seedRepository ?? InMemorySchoolRepository();

  final SchoolDataStore _store;
  final SchoolRepository _seedRepository;
  Future<void> _writeTail = Future<void>.value();

  @override
  Future<SchoolData> loadInitialData() async {
    final stored = await _store.read();
    if (stored != null) return _decode(stored);

    final initialData = await _seedRepository.loadInitialData();
    await save(initialData);
    return initialData;
  }

  @override
  Future<void> save(SchoolData data) {
    final snapshot = jsonEncode(_encode(data));
    final write = _writeTail.then((_) => _store.write(snapshot));
    // A failed write should report to its caller but must not poison later
    // writes in this repository instance.
    _writeTail = write.then<void>(
      (_) {},
      onError: (Object _, StackTrace __) {},
    );
    return write;
  }

  Map<String, Object?> _encode(SchoolData data) => {
    'schemaVersion': 1,
    'attendance': data.attendance.map((record) => record.toJson()).toList(),
    'grades': data.grades.map((record) => record.toJson()).toList(),
    'behaviorReports': data.behaviorReports
        .map((record) => record.toJson())
        .toList(),
    'checkInOut': data.checkInOut.map((record) => record.toJson()).toList(),
    'announcements': data.announcements
        .map((record) => record.toJson())
        .toList(),
    'schedule': data.schedule.map((record) => record.toJson()).toList(),
  };

  SchoolData _decode(String value) {
    final json = jsonDecode(value) as Map<String, dynamic>;
    if (json['schemaVersion'] != 1) {
      throw FormatException(
        'Unsupported school data schema: ${json['schemaVersion']}',
      );
    }

    List<T> records<T>(String key, T Function(Map<String, dynamic>) fromJson) {
      final values = json[key] as List<dynamic>;
      return values
          .map((value) => fromJson(value as Map<String, dynamic>))
          .toList();
    }

    return SchoolData(
      attendance: records('attendance', AttendanceRecord.fromJson),
      grades: records('grades', GradeRecord.fromJson),
      behaviorReports: records('behaviorReports', BehaviorReport.fromJson),
      checkInOut: records('checkInOut', CheckInOutRecord.fromJson),
      announcements: records('announcements', SchoolAnnouncement.fromJson),
      schedule: records('schedule', ScheduleItem.fromJson),
    );
  }
}
