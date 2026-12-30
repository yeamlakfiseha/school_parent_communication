import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parentlink/core/network/network_providers.dart';
import 'package:parentlink/features/parent/presentation/parent_providers.dart';

import '../data/backend_term_summary_service.dart';
import '../domain/term_summary_models.dart';
import '../domain/term_summary_service.dart';

/// Real AI summary service. It calls our server; the API key stays there.
/// Override this provider with [FakeTermSummaryService] in tests.
final termSummaryServiceProvider = Provider<TermSummaryService>(
  (ref) => BackendTermSummaryService(client: ref.watch(apiClientProvider)),
);

/// Maximum time the app waits before it reports a slow AI answer.
final termSummaryTimeoutProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 15),
);

/// Consent to send anonymous school records to the AI service.
///
/// Consent is explicit and lasts for the current app session. The parent can
/// withdraw it from the summary screen. No request is made before consent.
final aiConsentProvider = NotifierProvider<AiConsentController, bool>(
  AiConsentController.new,
);

class AiConsentController extends Notifier<bool> {
  @override
  bool build() => false;

  void grant() => state = true;

  void revoke() => state = false;
}

/// A summary the parent confirmed. Only confirmed summaries are kept.
class ConfirmedTermSummary {
  const ConfirmedTermSummary({
    required this.studentId,
    required this.text,
    required this.confirmedAt,
  });

  final String studentId;
  final String text;
  final DateTime confirmedAt;
}

final confirmedTermSummariesProvider =
    NotifierProvider<
      ConfirmedTermSummariesController,
      Map<String, ConfirmedTermSummary>
    >(ConfirmedTermSummariesController.new);

class ConfirmedTermSummariesController
    extends Notifier<Map<String, ConfirmedTermSummary>> {
  @override
  Map<String, ConfirmedTermSummary> build() => const {};

  void save(ConfirmedTermSummary summary) {
    state = {...state, summary.studentId: summary};
  }
}

enum TermSummaryStage {
  idle,
  loading,
  review,
  confirmed,
  refused,
  slow,
  invalid,
  unavailable,
  template,
}

class TermSummaryState {
  const TermSummaryState({
    this.stage = TermSummaryStage.idle,
    this.text,
    this.message = '',
  });

  final TermSummaryStage stage;
  final String? text;
  final String message;
}

/// State for the AI summary of one child.
final termSummaryControllerProvider =
    NotifierProvider.family<TermSummaryController, TermSummaryState, String>(
      TermSummaryController.new,
    );

class TermSummaryController extends Notifier<TermSummaryState> {
  TermSummaryController(this.studentId);

  final String studentId;
  TermSummaryRequest? _lastRequest;
  List<String> _lastForbidden = const [];

  @override
  TermSummaryState build() {
    final saved = ref.read(confirmedTermSummariesProvider)[studentId];
    if (saved == null) return const TermSummaryState();
    return TermSummaryState(
      stage: TermSummaryStage.confirmed,
      text: saved.text,
      message: 'This is the AI summary you confirmed.',
    );
  }

  Future<void> generate({
    required TermSummaryRequest request,
    required List<String> forbiddenTerms,
  }) async {
    if (state.stage == TermSummaryStage.loading) return;
    _lastRequest = request;
    _lastForbidden = forbiddenTerms;
    state = const TermSummaryState(stage: TermSummaryStage.loading);

    TermSummaryResult result;
    try {
      result = await ref
          .read(termSummaryServiceProvider)
          .summarize(request)
          .timeout(ref.read(termSummaryTimeoutProvider));
    } on TimeoutException {
      if (!ref.mounted) return;
      state = const TermSummaryState(
        stage: TermSummaryStage.slow,
        message:
            'The AI is taking too long to answer. Try again or use the template summary.',
      );
      return;
    } catch (_) {
      if (!ref.mounted) return;
      state = const TermSummaryState(
        stage: TermSummaryStage.unavailable,
        message:
            'The AI summary is not available right now. Try again or use the template summary.',
      );
      return;
    }
    if (!ref.mounted) return;

    switch (result.status) {
      case TermSummaryStatus.success:
        final checked = TermSummaryGuard.check(
          result.text,
          forbiddenTerms: forbiddenTerms,
        );
        if (checked.isSuccess) {
          state = TermSummaryState(
            stage: TermSummaryStage.review,
            text: checked.text,
            message: 'AI-generated draft. Check it before you use it.',
          );
        } else {
          state = _failureState(checked);
        }
      case TermSummaryStatus.refused:
      case TermSummaryStatus.slow:
      case TermSummaryStatus.invalid:
      case TermSummaryStatus.unavailable:
        state = _failureState(result);
    }
  }

  TermSummaryState _failureState(TermSummaryResult result) =>
      TermSummaryState(
        stage: switch (result.status) {
          TermSummaryStatus.refused => TermSummaryStage.refused,
          TermSummaryStatus.slow => TermSummaryStage.slow,
          TermSummaryStatus.invalid ||
          TermSummaryStatus.success => TermSummaryStage.invalid,
          TermSummaryStatus.unavailable => TermSummaryStage.unavailable,
        },
        message: result.message,
      );

  Future<void> retry() async {
    final request = _lastRequest;
    if (request == null) return;
    await generate(request: request, forbiddenTerms: _lastForbidden);
  }

  /// Saves the draft only after the parent confirms it.
  void confirm() {
    final draft = state.text;
    if (state.stage != TermSummaryStage.review || draft == null) return;
    ref
        .read(confirmedTermSummariesProvider.notifier)
        .save(
          ConfirmedTermSummary(
            studentId: studentId,
            text: draft,
            confirmedAt: ref.read(nowProvider)(),
          ),
        );
    state = TermSummaryState(
      stage: TermSummaryStage.confirmed,
      text: draft,
      message: 'This is the AI summary you confirmed.',
    );
  }

  /// Drops the draft without saving it.
  void discard() {
    state = const TermSummaryState();
  }

  /// Shows the local template summary (no AI).
  void useTemplate() {
    state = const TermSummaryState(stage: TermSummaryStage.template);
  }

  /// Returns to the start of the AI flow.
  void reset() {
    state = const TermSummaryState();
  }
}
