// Shared failure type for every REST call.
//
// The UI only needs to know that the request failed and what the parent can do
// about it, so each failure is sorted into a small set of kinds instead of
// leaking `SocketException`, `TimeoutException` or a raw status code.

/// What went wrong with one REST request.
enum ApiFailureKind {
  /// The phone has no connection, or the host name does not resolve.
  network,

  /// The server did not answer inside the client timeout.
  timeout,

  /// The answer arrived, but the body or one record could not be read.
  badResponse,

  /// The server rejected the request credentials (HTTP 401 or 403).
  unauthorized,

  /// The endpoint or the record does not exist (HTTP 404).
  notFound,

  /// The server answered with any other error status.
  server,
}

/// A REST failure with a short message that is safe to show to a user.
class ApiException implements Exception {
  const ApiException(this.kind, this.message, {this.statusCode, this.uri});

  final ApiFailureKind kind;
  final String message;
  final int? statusCode;
  final Uri? uri;

  /// `true` when a second attempt may succeed without a code change.
  bool get canRetry =>
      kind == ApiFailureKind.network ||
      kind == ApiFailureKind.timeout ||
      kind == ApiFailureKind.server;

  @override
  String toString() => message;
}
