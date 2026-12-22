import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/network/api_exception.dart';
import 'package:parentlink/features/school_data/data/datasources/school_remote_datasource.dart';
import 'package:parentlink/features/school_data/data/repositories/school_repository_impl.dart';

void main() {
  test(
    'maps HTTP 403 to an authorization failure through the repository',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        request.response.statusCode = HttpStatus.forbidden;
        request.response.write('{}');
        await request.response.close();
      });
      final client = HttpApiClient(
        baseUrl: 'http://${server.address.address}:${server.port}',
      );
      addTearDown(client.close);
      final repository = SchoolRepositoryImpl(
        SchoolRemoteDataSource(client: client),
      );

      await expectLater(
        repository.loadInitialData(),
        throwsA(
          isA<ApiException>()
              .having(
                (error) => error.kind,
                'kind',
                ApiFailureKind.unauthorized,
              )
              .having(
                (error) => error.statusCode,
                'status',
                HttpStatus.forbidden,
              )
              .having((error) => error.canRetry, 'canRetry', isFalse),
        ),
      );
    },
  );
}
