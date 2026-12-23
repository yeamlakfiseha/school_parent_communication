// Starts an isolated SQLite demo server and checks the real REST client.
import 'dart:convert';
import 'dart:io';

import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/network/api_exception.dart';
import 'package:parentlink/features/school_data/data/datasources/school_remote_datasource.dart';

Future<void> main() async {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = socket.port;
  await socket.close();
  final client = HttpApiClient(
    baseUrl: 'http://127.0.0.1:$port',
    timeout: const Duration(seconds: 3),
  );
  final source = SchoolRemoteDataSource(client: client);
  Process? server;

  Future<void> start() async {
    server = await Process.start(
      'node',
      ['src/server.js'],
      workingDirectory: 'backend',
      environment: {'PORT': '$port', 'SCHOOL_DB_PATH': ':memory:'},
    );
    await server!.stdout
        .transform(utf8.decoder)
        .first
        .timeout(const Duration(seconds: 10));
  }

  Future<void> stop() async {
    server?.kill();
    if (server != null) await server!.exitCode;
    server = null;
  }

  try {
    await start();
    final data = await source.fetchSchoolData();
    await source.saveSchoolData(data);
    await source.fetchSchoolData();
    stdout.writeln('PASS: live GET, POST and read-back');
    try {
      await client.getJson('/missing');
      throw StateError('Expected HTTP 404');
    } on ApiException catch (error) {
      if (error.kind != ApiFailureKind.notFound || error.statusCode != 404) {
        rethrow;
      }
      stdout.writeln('PASS: HTTP 404 is reported as not found');
    }
    await stop();
    try {
      await source.fetchSchoolData();
      throw StateError('Expected a connection failure');
    } on ApiException catch (error) {
      if (!error.canRetry) rethrow;
      stdout.writeln('PASS: stopped server reports ${error.kind.name}');
    }
    await start();
    await source.fetchSchoolData();
    stdout.writeln('PASS: retry after server restart');
  } finally {
    client.close();
    await stop();
  }
}
