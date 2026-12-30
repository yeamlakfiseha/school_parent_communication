import 'dart:async';

import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/network/api_exception.dart';

import '../domain/term_summary_models.dart';
import '../domain/term_summary_service.dart';

/// Calls our own server's `POST /api/term-summary` endpoint.
///
/// The app never holds an AI provider key. The server adds the key and calls
/// the hosted model. Slow, refused, wrong and unavailable answers become
/// separate [TermSummaryResult] values so the screen can explain each case.
class BackendTermSummaryService implements TermSummaryService {
  const BackendTermSummaryService({
    required ApiClient client,
    this.path = '/api/term-summary',
    this.timeout = const Duration(seconds: 12),
  }) : _client = client;

  final ApiClient _client;
  final String path;
  final Duration timeout;

  @override
  Future<TermSummaryResult> summarize(TermSummaryRequest request) async {
    try {
      final body = await _client.postJson(path, request.toJson()).timeout(
        timeout,
      );
      if (body is! Map) {
        return TermSummaryResult.invalid(
          'The AI server sent an answer the app cannot read, so nothing was used.',
        );
      }
      final summary = body['summary'];
      if (summary is! String || summary.trim().isEmpty) {
        return TermSummaryResult.invalid(
          'The AI server sent an empty summary, so nothing was used.',
        );
      }
      return TermSummaryResult.success(summary.trim());
    } on TimeoutException {
      return TermSummaryResult.slow(
        'The AI is taking too long to answer. Try again or use the template summary.',
      );
    } on ApiException catch (error) {
      if (error.kind == ApiFailureKind.timeout ||
          error.statusCode == 408 ||
          error.statusCode == 504) {
        return TermSummaryResult.slow(
          'The AI is taking too long to answer. Try again or use the template summary.',
        );
      }
      if (error.statusCode == 422) {
        return TermSummaryResult.refused(
          'The AI refused to write this summary, so nothing was used.',
        );
      }
      if (error.statusCode == 502 || error.kind == ApiFailureKind.badResponse) {
        return TermSummaryResult.invalid(
          'The AI server sent an answer that looks wrong, so nothing was used.',
        );
      }
      return TermSummaryResult.unavailable(
        'The AI summary is not available right now. Try again or use the template summary.',
      );
    } catch (_) {
      return TermSummaryResult.unavailable(
        'The AI summary is not available right now. Try again or use the template summary.',
      );
    }
  }
}
