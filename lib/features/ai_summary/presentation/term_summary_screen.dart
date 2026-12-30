import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parentlink/core/widgets/parent_link_widgets.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';
import 'package:parentlink/features/school_data/presentation/school_data_state.dart';
import 'package:parentlink/features/students/domain/student.dart';
import 'package:parentlink/features/students/presentation/students_provider.dart';

import '../../parent/presentation/parent_providers.dart';
import '../../parent/presentation/widgets/parent_states.dart';
import '../domain/term_summary_models.dart';
import 'term_summary_providers.dart';

class TermSummaryScreen extends ConsumerWidget {
  const TermSummaryScreen({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schoolData = ref.watch(schoolDataProvider);
    final unavailable = schoolDataUnavailable(ref, schoolData);
    if (unavailable != null) return unavailable;
    final children = ref.watch(parentChildrenProvider);
    return children.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ParentErrorState(
        message: '$error',
        onRetry: () => ref.invalidate(studentsProvider),
      ),
      data: (students) {
        final student = _find(students, studentId);
        if (student == null) {
          return ChildNotLinked(
            onBack: () => Navigator.maybePop(context),
          );
        }
        return _SummaryBody(student: student);
      },
    );
  }
}

class _SummaryBody extends ConsumerWidget {
  const _SummaryBody({required this.student});

  final Student student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(childRecordsProvider(student.id));
    final term = records.grades.isEmpty ? 'Term 1' : records.grades.first.term;
    final request = TermSummaryRequest.fromRecords(
      records: records,
      term: term,
      studentName: student.name,
      studentId: student.id,
    );
    final forbiddenTerms = <String>[
      student.id,
      student.name,
      ...student.name.split(RegExp(r'\s+')),
    ].where((term) => term.trim().length >= 2).toList();
    final consent = ref.watch(aiConsentProvider);
    final summaryState = ref.watch(termSummaryControllerProvider(student.id));
    final controller = ref.read(
      termSummaryControllerProvider(student.id).notifier,
    );
    final template = buildTemplateTermSummary(
      studentName: student.name,
      records: records,
    );
    final average = records.grades.isEmpty
        ? 0.0
        : records.grades.map((item) => item.score).reduce((a, b) => a + b) /
              records.grades.length;
    final present = records.attendance
        .where((item) => item.status.name == 'present')
        .length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PageIntro(
          eyebrow: '$term · AI summary',
          title: 'A quick summary',
          subtitle: 'A plain-language view of the records currently available.',
        ),
        if (summaryState.stage == TermSummaryStage.template) ...[
          _TemplateCard(
            studentName: student.name,
            text: template,
            onBack: controller.reset,
          ),
        ] else ...[
          const _DisclosureCard(),
          if (!consent)
            _ConsentCard(
              onAgree: () => ref.read(aiConsentProvider.notifier).grant(),
              onTemplate: controller.useTemplate,
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'AI consent is on for this session. Only anonymous '
                      'school records are sent.',
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      ref.read(aiConsentProvider.notifier).revoke();
                      controller.reset();
                    },
                    child: const Text('Withdraw'),
                  ),
                ],
              ),
            ),
            _StageView(
              state: summaryState,
              request: request,
              forbiddenTerms: forbiddenTerms,
              controller: controller,
            ),
          ],
        ],
        const SectionHeading('At a glance'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Average score',
                  value: '${average.toStringAsFixed(0)}%',
                  icon: Icons.school_outlined,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Present records',
                  value: '$present',
                  icon: Icons.event_available_outlined,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DisclosureCard extends StatelessWidget {
  const _DisclosureCard();

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Chip(
            avatar: Icon(Icons.auto_awesome, size: 17),
            label: Text('AI-assisted · not an official school report'),
          ),
          const SizedBox(height: 6),
          Text(
            'AI can be wrong. You review the draft and confirm it before the '
            'app saves it.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}

class _ConsentCard extends StatelessWidget {
  const _ConsentCard({required this.onAgree, required this.onTemplate});

  final VoidCallback onAgree;
  final VoidCallback onTemplate;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Before we use AI',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'To write a summary, the app sends these details to our school '
            'server and a hosted AI service: attendance counts, subject '
            'scores and behavior note descriptions.',
          ),
          const SizedBox(height: 8),
          const Text(
            'It does not send your child\'s name or student ID. The AI can '
            'make mistakes. Nothing is saved until you check and confirm the '
            'draft.',
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onAgree,
            icon: const Icon(Icons.auto_awesome_outlined),
            label: const Text('Agree to use AI'),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: onTemplate,
            child: const Text('Use template summary instead (no AI)'),
          ),
        ],
      ),
    ),
  );
}

class _StageView extends StatelessWidget {
  const _StageView({
    required this.state,
    required this.request,
    required this.forbiddenTerms,
    required this.controller,
  });

  final TermSummaryState state;
  final TermSummaryRequest request;
  final List<String> forbiddenTerms;
  final TermSummaryController controller;

  @override
  Widget build(BuildContext context) {
    switch (state.stage) {
      case TermSummaryStage.idle:
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          child: FilledButton.icon(
            onPressed: () => controller.generate(
              request: request,
              forbiddenTerms: forbiddenTerms,
            ),
            icon: const Icon(Icons.auto_awesome_outlined),
            label: const Text('Generate AI summary'),
          ),
        );
      case TermSummaryStage.loading:
        return const _StatusCard(
          title: 'Writing summary...',
          message: 'This can take a few seconds. Please wait.',
          showProgress: true,
        );
      case TermSummaryStage.review:
        return _ReviewCard(
          text: state.text ?? '',
          onConfirm: controller.confirm,
          onDiscard: controller.discard,
        );
      case TermSummaryStage.confirmed:
        return _ConfirmedCard(
          text: state.text ?? '',
          onReset: controller.reset,
        );
      case TermSummaryStage.refused:
      case TermSummaryStage.slow:
      case TermSummaryStage.invalid:
      case TermSummaryStage.unavailable:
        return _FailureCard(
          stage: state.stage,
          message: state.message,
          onRetry: controller.retry,
          onTemplate: controller.useTemplate,
        );
      case TermSummaryStage.template:
        return const SizedBox.shrink();
    }
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.title,
    required this.message,
    this.showProgress = false,
  });

  final String title;
  final String message;
  final bool showProgress;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showProgress)
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          else
            const Icon(Icons.info_outline),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(message),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.text,
    required this.onConfirm,
    required this.onDiscard,
  });

  final String text;
  final VoidCallback onConfirm;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Chip(
            avatar: Icon(Icons.auto_awesome, size: 17),
            label: Text('AI-generated draft · check before using'),
          ),
          const SizedBox(height: 8),
          Text(text, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 10),
          Text(
            'AI-generated. Check it against school records. It is not an '
            'official school report.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onConfirm,
                  child: const Text('Confirm summary'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: onDiscard,
                  child: const Text('Discard'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _ConfirmedCard extends StatelessWidget {
  const _ConfirmedCard({required this.text, required this.onReset});

  final String text;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Chip(
            avatar: Icon(Icons.verified_outlined, size: 17),
            label: Text('AI-generated · confirmed by you'),
          ),
          const SizedBox(height: 8),
          Text(text, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 10),
          Text(
            'This summary was checked and confirmed by you. It is not an '
            'official school report.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onReset,
            child: const Text('Generate a new summary'),
          ),
        ],
      ),
    ),
  );
}

class _FailureCard extends StatelessWidget {
  const _FailureCard({
    required this.stage,
    required this.message,
    required this.onRetry,
    required this.onTemplate,
  });

  final TermSummaryStage stage;
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onTemplate;

  @override
  Widget build(BuildContext context) {
    final title = switch (stage) {
      TermSummaryStage.refused => 'The AI refused to write this summary',
      TermSummaryStage.slow => 'The AI is taking too long',
      TermSummaryStage.invalid => 'The AI answer looked wrong',
      _ => 'The AI summary is not available',
    };
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(message),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: onRetry,
                    child: const Text('Try again'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onTemplate,
                    child: const Text('Use template summary'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.studentName,
    required this.text,
    required this.onBack,
  });

  final String studentName;
  final String text;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            studentName,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Text(text, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          const Chip(
            avatar: Icon(Icons.description_outlined, size: 17),
            label: Text('Template summary · no AI'),
          ),
          Text(
            'This text was built on the phone from the same records. It is not '
            'an official school report.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onBack,
            child: const Text('Try AI summary'),
          ),
        ],
      ),
    ),
  );
}

Student? _find(List<Student> children, String id) {
  for (final child in children) {
    if (child.id == id) return child;
  }
  return null;
}
