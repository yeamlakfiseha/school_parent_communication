// Generated with Claude, updated with Antigravity (Gemini 4 Hydrogen (High)), reviewed by Tamirat Petros

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/in_memory_school_repository.dart';
import '../domain/school_record.dart';
import '../domain/school_repository.dart';

final schoolRepositoryProvider = Provider<SchoolRepository>(
  (ref) => InMemorySchoolRepository(),
);

final schoolDataProvider =
    AsyncNotifierProvider<SchoolDataController, SchoolData>(
      SchoolDataController.new,
    );

class SchoolDataController extends AsyncNotifier<SchoolData> {
  Future<void> _pendingWrite = Future<void>.value();

  @override
  Future<SchoolData> build() =>
      ref.read(schoolRepositoryProvider).loadInitialData();

  Future<void> _update(SchoolData Function(SchoolData) change) {
    final operation = _pendingWrite.then((_) async {
      final next = change(state.requireValue);
      final repository = ref.read(schoolRepositoryProvider);
      if (repository is! SchoolDataWriter) {
        throw UnsupportedError('This school data repository is read-only.');
      }
      await (repository as SchoolDataWriter).save(next);
      state = AsyncData(next);
    });
    // A failed save must not block the next one.
    _pendingWrite = operation.then<void>((_) {}, onError: (_, _) {});
    return operation;
  }

  String _actorName(String fallback) {
    final user = ref.read(authControllerProvider).asData?.value;
    if (user == null || user.name.trim().isEmpty) return fallback;
    return user.name;
  }

  Future<void> setAttendance(String studentId, AttendanceStatus status) {
    final today = DateTime.now();
    return _update((data) {
      final remaining = data.attendance.where(
        (item) => item.studentId != studentId || !_sameDay(item.date, today),
      );
      return data.copyWith(
        attendance: [
          ...remaining,
          AttendanceRecord(
            id: 'a-${today.microsecondsSinceEpoch}-$studentId',
            studentId: studentId,
            date: today,
            status: status,
            recordedBy: _actorName('Ms. Selam'),
          ),
        ],
      );
    });
  }

  Future<void> addGrade({
    required String studentId,
    required String subject,
    required double score,
    String term = 'Term 1',
  }) {
    final now = DateTime.now();
    return _update(
      (data) => data.copyWith(
        grades: [
          ...data.grades,
          GradeRecord(
            id: 'g-${now.microsecondsSinceEpoch}',
            studentId: studentId,
            subject: subject,
            score: score,
            term: term,
            date: now,
            recordedBy: _actorName('Ms. Selam'),
          ),
        ],
      ),
    );
  }

  Future<void> addBehavior({
    required String studentId,
    required String description,
    required BehaviorSeverity severity,
  }) {
    final now = DateTime.now();
    return _update(
      (data) => data.copyWith(
        behaviorReports: [
          ...data.behaviorReports,
          BehaviorReport(
            id: 'b-${now.microsecondsSinceEpoch}',
            studentId: studentId,
            description: description,
            severity: severity,
            status: 'New',
            date: now,
            reportedBy: _actorName('Ms. Selam'),
          ),
        ],
      ),
    );
  }

  Future<void> addAnnouncement({
    required String title,
    required String message,
    required String kind,
  }) {
    final now = DateTime.now();
    return _update(
      (data) => data.copyWith(
        announcements: [
          SchoolAnnouncement(
            id: 'n-${now.microsecondsSinceEpoch}',
            title: title,
            message: message,
            kind: kind,
            date: now,
            createdBy: _actorName('Principal'),
          ),
          ...data.announcements,
        ],
      ),
    );
  }

  Future<void> addSchedule({
    required String title,
    required String description,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final now = DateTime.now();
    return _update(
      (data) => data.copyWith(
        schedule: [
          ScheduleItem(
            id: 'sc-${now.microsecondsSinceEpoch}',
            title: title,
            description: description,
            startDate: startDate,
            endDate: endDate,
          ),
          ...data.schedule,
        ],
      ),
    );
  }

  Future<void> recordCheckIn(String studentId, {required bool checkedIn}) {
    final now = DateTime.now();
    return _update(
      (data) => data.copyWith(
        checkInOut: [
          ...data.checkInOut,
          CheckInOutRecord(
            id: 'c-${now.microsecondsSinceEpoch}',
            studentId: studentId,
            checkedIn: checkedIn,
            time: now,
            recordedBy: _actorName('Ms. Selam'),
          ),
        ],
      ),
    );
  }
}

bool _sameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;
