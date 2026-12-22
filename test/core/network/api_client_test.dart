import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/network/api_exception.dart';

void main() {
  late HttpServer server;
  late String baseUrl;
  late HttpApiClient client;
  final requests = <Uri>[];
  final authorization = <String?>[];

  Future<void> startServer({
    int status = 200,
    String body = '{"ok":true}',
    Duration delay = Duration.zero,
  }) async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      requests.add(request.uri);
      if (delay > Duration.zero) await Future<void>.delayed(delay);
      request.response.statusCode = status;
      request.response.write(body);
      await request.response.close();
    });
    baseUrl = 'http://${server.address.address}:${server.port}';
    client = HttpApiClient(
      baseUrl: baseUrl,
      timeout: const Duration(milliseconds: 200),
    );
  }

  setUp(() {
    requests.clear();
    authorization.clear();
  });

  tearDown(() async {
    client.close();
    await server.close(force: true);
  });

  test('decodes a JSON object on a 200 answer', () async {
    await startServer(body: jsonEncode({'grades': []}));

    final body = await client.getJson('/api/school-data');

    expect(body, isA<Map<String, dynamic>>());
    expect(requests.single.path, '/api/school-data');
  });

  test('joins base URL and path without a double slash', () async {
    await startServer();

    await client.getJson('health', query: {'studentId': 's-101'});

    expect(requests.single.path, '/health');
    expect(requests.single.queryParameters, {'studentId': 's-101'});
  });

  test('maps 401 to unauthorized', () async {
    await startServer(status: 401, body: '{}');

    expect(
      client.getJson('/api/school-data'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiFailureKind.unauthorized,
        ),
      ),
    );
  });

  test('maps 404 to notFound', () async {
    await startServer(status: 404, body: '{}');

    expect(
      client.getJson('/api/school-data'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiFailureKind.notFound,
        ),
      ),
    );
  });

  test('maps 500 to server and allows a retry', () async {
    await startServer(status: 500, body: 'oops');

    expect(
      client.getJson('/api/school-data'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.kind, 'kind', ApiFailureKind.server)
            .having((error) => error.statusCode, 'status', 500)
            .having((error) => error.canRetry, 'canRetry', isTrue),
      ),
    );
  });

  test('rejects a body that is not JSON', () async {
    await startServer(body: '<html>not json</html>');

    expect(
      client.getJson('/api/school-data'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiFailureKind.badResponse,
        ),
      ),
    );
  });

  test('rejects an empty 200 answer', () async {
    await startServer(body: '');

    expect(
      client.getJson('/api/school-data'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiFailureKind.badResponse,
        ),
      ),
    );
  });

  test('maps a slow answer to timeout', () async {
    await startServer(delay: const Duration(seconds: 2));

    expect(
      client.getJson('/api/school-data'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiFailureKind.timeout,
        ),
      ),
    );
  });

  test('maps a dropped connection to network', () async {
    await startServer();
    // A socket that accepts the call and closes it at once, like a lost link.
    final raw = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    raw.listen((socket) => socket.destroy());
    client.close();
    client = HttpApiClient(
      baseUrl: 'http://${InternetAddress.loopbackIPv4.address}:${raw.port}',
      timeout: const Duration(seconds: 2),
    );
    addTearDown(raw.close);

    expect(
      client.getJson('/api/school-data'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiFailureKind.network,
        ),
      ),
    );
  });

  group('authentication', () {
    Future<HttpApiClient> clientWithToken(String? token) async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        authorization.add(
          request.headers.value(HttpHeaders.authorizationHeader),
        );
        request.response.write('{"ok":true}');
        await request.response.close();
      });
      final authClient = HttpApiClient(
        baseUrl: 'http://${server.address.address}:${server.port}',
        readToken: () async => token,
      );
      addTearDown(authClient.close);
      return authClient;
    }

    test('sends the token as a bearer header', () async {
      final authClient = await clientWithToken('session-token');

      await authClient.getJson('/api/school-data');

      expect(authorization.single, 'Bearer session-token');
    });

    test('sends no authorization header without a token', () async {
      final authClient = await clientWithToken(null);

      await authClient.getJson('/api/school-data');

      expect(authorization.single, isNull);
    });
  });

  group('POST', () {
    test('sends a JSON body and accepts an empty 204 answer', () async {
      final bodies = <String>[];
      String? contentType;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        contentType = request.headers.contentType?.mimeType;
        bodies.add(await utf8.decoder.bind(request).join());
        request.response.statusCode = 204;
        await request.response.close();
      });
      final postClient = HttpApiClient(
        baseUrl: 'http://${server.address.address}:${server.port}',
      );
      addTearDown(postClient.close);

      final answer = await postClient.postJson('/api/school-data', {
        'grades': [
          {'id': 'g1'},
        ],
      });

      expect(answer, isNull);
      expect(contentType, 'application/json');
      expect(jsonDecode(bodies.single), {
        'grades': [
          {'id': 'g1'},
        ],
      });
    });

    test('maps an error status on POST to server', () async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        await utf8.decoder.bind(request).join();
        request.response.statusCode = 500;
        await request.response.close();
      });
      final postClient = HttpApiClient(
        baseUrl: 'http://${server.address.address}:${server.port}',
      );
      addTearDown(postClient.close);

      expect(
        postClient.postJson('/api/school-data', {}),
        throwsA(
          isA<ApiException>().having(
            (error) => error.kind,
            'kind',
            ApiFailureKind.server,
          ),
        ),
      );
    });
  });
}
