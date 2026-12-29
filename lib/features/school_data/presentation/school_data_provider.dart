// Generated with Claude, updated with Antigravity (Gemini 4 Hydrogen (High)), reviewed by Tamirat Petros

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parentlink/core/config/app_flavor.dart';
import 'package:parentlink/core/network/network_providers.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/datasources/school_remote_datasource.dart';
import '../data/firebase_school_repository.dart';
import '../data/in_memory_school_repository.dart';
import '../data/local_school_repository.dart';
import '../data/repositories/school_repository_impl.dart';
import '../domain/school_record.dart';
import '../domain/school_repository.dart';

/// REST access to the school records.
final schoolRemoteDataSourceProvider = Provider<SchoolRemoteDataSource>(
  (ref) => SchoolRemoteDataSource(client: ref.watch(apiClientProvider)),
);

/// Every source the app can read school data from.
///
/// The list is the agreed contract between #19 (REST), #16 (local storage) and
/// #20 (Firebase). Each one adds a value here and a case in
/// [schoolRepositoryProvider]. No other file chooses a source, and `main.dart`
/// never overrides this provider.
enum SchoolDataSourceKind {
  /// Reads from the Express API when `USE_REST_API` is true.
  restApi,

  /// Reads and writes via Cloud Firestore when Firebase is configured.
  firebase,

  /// Saves records in local storage (#16). Default when REST and Firebase are off.
  local,

  /// Demo data held in memory. Default for tests and the offline walkthrough.
  inMemory,
}

/// Resolves the active [SchoolDataSourceKind] for [flavor].
///
/// In `production`, silently falling back to local demo storage is disallowed:
/// either Firebase or REST with a configured base URL must be active, otherwise
/// a [StateError] is thrown so missing production configuration is reported
/// clearly.
SchoolDataSourceKind resolveSchoolDataSourceKind({
  required bool useFirebase,
  required bool useRest,
  required AppFlavor flavor,
  String? restBaseUrl,
}) {
  if (useFirebase) {
    return SchoolDataSourceKind.firebase;
  }
  if (useRest) {
    final resolvedUrl = restBaseUrl ?? resolveApiBaseUrl(flavor: flavor);
    if (flavor.isProduction && resolvedUrl.trim().isEmpty) {
      throw StateError(
        'Production REST mode requires API_BASE_URL to be configured.',
      );
    }
    return SchoolDataSourceKind.restApi;
  }
  if (flavor.isProduction) {
    throw StateError(
      'Production flavour requires Firebase or REST endpoint configuration. '
      'Provide FIREBASE_* dart-defines or USE_REST_API=true with API_BASE_URL.',
    );
  }
  return SchoolDataSourceKind.local;
}

/// Which source is active. Override it in a test to pin a source.
final schoolDataSourceProvider = Provider<SchoolDataSourceKind>(
  (ref) => resolveSchoolDataSourceKind(
    useFirebase: ref.watch(useFirebaseProvider),
    useRest: useRestApi,
    flavor: ref.watch(appFlavorProvider),
  ),
);

/// The active repository. This is the only place that picks a source.
final schoolRepositoryProvider = Provider<SchoolRepository>(
  (ref) => switch (ref.watch(schoolDataSourceProvider)) {
    SchoolDataSourceKind.restApi => SchoolRepositoryImpl(
      ref.watch(schoolRemoteDataSourceProvider),
    ),
    SchoolDataSourceKind.firebase => FirebaseSchoolRepository(
      currentUser: () => ref.watch(authControllerProvider).asData?.value,
    ),
    SchoolDataSourceKind.local => LocalSchoolRepository(
      store: FileSchoolDataStore(),
    ),
    SchoolDataSourceKind.inMemory => InMemorySchoolRepository(),
  },
);

/// No automatic retry: a failed REST load stays visible and the parent taps
/// "Retry" (`ref.invalidate(schoolDataProvider)`), so a down server is not
/// hit with background requests in a loop.
final schoolDataProvider =
    AsyncNotifierProvider<SchoolDataController, SchoolData>(
      SchoolDataController.new,
      retry: (_, _) => null,
    );

class SchoolDataController extends AsyncNotifier<SchoolData> {
  Future<void> _pendingWrite = Future<void>.value();

  @override
  Future<SchoolData> build() =>
      ref.read(schoolRepositoryProvider).loadInitialData();

  Future<void> _update(SchoolData Function(SchoolData) change) {
    final operation = _pendingWrite.then((_) async {
      final next = change(state.requireValue);
      await ref.read(schoolRepositoryProvider).save(next);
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
