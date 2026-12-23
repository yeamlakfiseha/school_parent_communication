// Checks a real school-data endpoint against the contract in docs/rest-api.md.
//
// Run it against the Express backend before a demo:
//   dart run tool/verify_backend.dart http://localhost:3000
//   dart run tool/verify_backend.dart https://host --token "$TOKEN"
//
// It reads the answer with the same client and parser the app uses, so a PASS
// here means the app can load that server.

import 'dart:io';
import 'dart:convert';

import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/network/api_exception.dart';
import 'package:parentlink/features/school_data/data/datasources/school_remote_datasource.dart';
import 'package:parentlink/features/school_data/domain/school_repository.dart';

Future<void> main(List<String> args) async {
  final baseUrl = args.isNotEmpty
      ? args.first
      : Platform.environment['API_BASE_URL'] ?? 'http://127.0.0.1:3999';
  final tokenIndex = args.indexOf('--token');
  final token = tokenIndex >= 0 && args.length > tokenIndex + 1
      ? args[tokenIndex + 1]
      : Platform.environment['API_TOKEN'];

  final client = HttpApiClient(baseUrl: baseUrl, readToken: () async => token);
  stdout.writeln('GET $baseUrl/api/school-data');
  stdout.writeln(token == null ? 'Auth: none' : 'Auth: bearer token');

  try {
    final SchoolData data = await SchoolRemoteDataSource(
      client: client,
    ).fetchSchoolData();
    final counts = {
      'attendance': data.attendance.length,
      'grades': data.grades.length,
      'behaviorReports': data.behaviorReports.length,
      'checkInOut': data.checkInOut.length,
      'announcements': data.announcements.length,
      'schedule': data.schedule.length,
    };
    for (final entry in counts.entries) {
      stdout.writeln('${entry.key}: ${entry.value}');
    }
    final empty = counts.entries.where((entry) => entry.value == 0).toList();
    if (empty.isEmpty) {
      stdout.writeln('PASS: all six lists have records.');
    } else {
      stdout.writeln(
        'PASS with notes: ${empty.map((entry) => entry.key).join(', ')} '
        'came back empty.',
      );
    }
    if (args.contains('--verify-write')) {
      final uri = Uri.parse(baseUrl);
      if (!const {'localhost', '127.0.0.1', '::1'}.contains(uri.host)) {
        throw ArgumentError('--verify-write is limited to a local demo server');
      }
      // This endpoint replaces the entire snapshot. Use only with the
      // isolated local demo database and no concurrent writers.
      final original = await client.getJson('/api/school-data');
      await client.postJson('/api/school-data', original);
      final restored = await client.getJson('/api/school-data');
      if (jsonEncode(original) != jsonEncode(restored)) {
        throw StateError('Read-back differs after the snapshot write');
      }
      stdout.writeln('PASS: local snapshot POST and read-back.');
    }
  } on ApiException catch (error) {
    stderr.writeln('FAIL: ${error.kind.name}: ${error.message}');
    if (error.uri != null) stderr.writeln('URL: ${error.uri}');
    exitCode = 1;
  } finally {
    client.close();
  }
}
