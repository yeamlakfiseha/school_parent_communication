import 'term_summary_models.dart';

/// The one contract for asking for a term summary.
///
/// The real implementation calls our own server. The server keeps the AI
/// provider key. Tests and offline demos can use the fake implementation.
abstract interface class TermSummaryService {
  Future<TermSummaryResult> summarize(TermSummaryRequest request);
}
