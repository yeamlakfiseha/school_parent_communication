// Reads school records from the REST service.
//
// The data source owns the endpoint path and the response parsing. It knows no
// Riverpod and no widgets, so it can be tested with a fake [ApiClient].

import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/network/api_exception.dart';
import 'package:parentlink/features/school_data/domain/school_repository.dart';

import '../models/school_data_response.dart';

/// REST fields and paths for the school-data endpoint.
class SchoolRemoteDataSource {
  const SchoolRemoteDataSource({
    required ApiClient client,
    this.recordsPath = '/api/school-data',
  }) : _client = client;

  final ApiClient _client;

  /// Path of the endpoint that returns attendance, grades, behavior reports,
  /// check-in/out records, announcements and the schedule.
  final String recordsPath;

  /// Loads every record the parent and teacher screens read.
  ///
  /// Throws [ApiException] on a network failure, a timeout, an error status, or
  /// an answer that does not match the agreed shape.
  Future<SchoolData> fetchSchoolData() async {
    final body = await _client.getJson(recordsPath);
    return SchoolDataResponse.fromBody(body).toDomain();
  }
}
