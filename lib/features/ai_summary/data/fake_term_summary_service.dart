import '../domain/term_summary_models.dart';
import '../domain/term_summary_service.dart';

/// Test fake for [TermSummaryService].
///
/// It records every request, can wait for a delay (to test the slow state),
/// and returns whatever [result] is configured.
class FakeTermSummaryService implements TermSummaryService {
  FakeTermSummaryService({
    TermSummaryResult? result,
    this.delay = Duration.zero,
    this.onSummarize,
  }) : result =
           result ??
           TermSummaryResult.success(
             'The student attends most days and works well in Mathematics. '
             'English is the strongest subject, while Biology needs more '
             'practice. A teacher note says the student helped a classmate. '
             'This AI draft is not an official school report.',
           );

  TermSummaryResult result;
  Duration delay;
  Future<TermSummaryResult> Function(TermSummaryRequest request)? onSummarize;

  int calls = 0;
  TermSummaryRequest? lastRequest;

  @override
  Future<TermSummaryResult> summarize(TermSummaryRequest request) async {
    calls++;
    lastRequest = request;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final custom = onSummarize;
    if (custom != null) return custom(request);
    return result;
  }
}
