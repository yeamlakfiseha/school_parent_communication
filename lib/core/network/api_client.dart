// Shared REST client for the whole app.
//
// Only `dart:io` is used, so the project needs no new package. Every call is
// wrapped in one timeout and every failure becomes an [ApiException], which
// keeps the data sources free of platform error types.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'api_exception.dart';

/// Reads JSON from one REST service.
///
/// Data sources depend on this interface, so tests can pass a fake instead of
/// opening a socket.
abstract interface class ApiClient {
  /// Sends `GET` to [path] and returns the decoded JSON body.
  ///
  /// Throws [ApiException] on a network error, a timeout, an error status or a
  /// body that is not JSON.
  Future<Object?> getJson(String path, {Map<String, String>? query});
}

/// [ApiClient] backed by [HttpClient].
class HttpApiClient implements ApiClient {
  HttpApiClient({
    required this.baseUrl,
    this.timeout = const Duration(seconds: 10),
    HttpClient? httpClient,
  }) : _client = httpClient ?? HttpClient();

  /// Scheme, host and port of the REST service, for example
  /// `http://10.0.2.2:3000`.
  final String baseUrl;

  /// Total time allowed for one request, including the response body.
  final Duration timeout;

  final HttpClient _client;

  @override
  Future<Object?> getJson(String path, {Map<String, String>? query}) async {
    final uri = _resolve(path, query);
    try {
      return await _send(uri).timeout(timeout);
    } on TimeoutException {
      throw ApiException(
        ApiFailureKind.timeout,
        'The school server took too long to answer. Try again.',
        uri: uri,
      );
    } on SocketException {
      throw ApiException(
        ApiFailureKind.network,
        'No connection to the school server. Check the internet and try again.',
        uri: uri,
      );
    } on HttpException {
      throw ApiException(
        ApiFailureKind.network,
        'The connection to the school server closed early. Try again.',
        uri: uri,
      );
    }
  }

  /// Closes the underlying connection pool.
  void close() => _client.close(force: true);

  Uri _resolve(String path, Map<String, String>? query) {
    final base = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    final relative = path.startsWith('/') ? path.substring(1) : path;
    final uri = Uri.parse('$base$relative');
    if (query == null || query.isEmpty) return uri;
    return uri.replace(queryParameters: query);
  }

  Future<Object?> _send(Uri uri) async {
    final request = await _client.getUrl(uri);
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();

    final status = response.statusCode;
    if (status == HttpStatus.unauthorized || status == HttpStatus.forbidden) {
      throw ApiException(
        ApiFailureKind.unauthorized,
        'The school server did not accept this account. Sign in again.',
        statusCode: status,
        uri: uri,
      );
    }
    if (status == HttpStatus.notFound) {
      throw ApiException(
        ApiFailureKind.notFound,
        'The school server has no data at this address.',
        statusCode: status,
        uri: uri,
      );
    }
    if (status < 200 || status >= 300) {
      throw ApiException(
        ApiFailureKind.server,
        'The school server failed with status $status. Try again.',
        statusCode: status,
        uri: uri,
      );
    }
    if (body.trim().isEmpty) {
      throw ApiException(
        ApiFailureKind.badResponse,
        'The school server sent an empty answer.',
        statusCode: status,
        uri: uri,
      );
    }
    try {
      return jsonDecode(body);
    } on FormatException {
      throw ApiException(
        ApiFailureKind.badResponse,
        'The school server sent data the app cannot read.',
        statusCode: status,
        uri: uri,
      );
    }
  }
}
