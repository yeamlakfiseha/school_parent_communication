// Generated with Claude, reviewed by Tamirat Petros

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/parent_link_widgets.dart';
import '../../school_data/domain/school_record.dart';
import '../../school_data/presentation/school_data_provider.dart';
import '../../school_data/presentation/school_data_state.dart';
import '../../students/domain/student.dart';
import '../../students/presentation/students_provider.dart';

class TermSummaryScreen extends ConsumerWidget {
  const TermSummaryScreen({super.key, required this.studentId});
  final String studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schoolData = ref.watch(schoolDataProvider);
    final unavailable = schoolDataUnavailable(ref, schoolData);
    if (unavailable != null) return unavailable;
    final data = schoolData.requireValue;
    final students =
        ref.watch(studentsProvider).asData?.value ?? const <Student>[];
    if (students.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final student = students.firstWhere(
      (item) => item.id == studentId,
      orElse: () => students.first,
    );
    final grades =
        data.grades.where((item) => item.studentId == student.id).toList()
          ..sort((a, b) => b.score.compareTo(a.score));
    final attendance = data.attendance
        .where((item) => item.studentId == student.id)
        .toList();
    final average = grades.isEmpty
        ? 0.0
        : grades.map((item) => item.score).reduce((a, b) => a + b) /
              grades.length;
    final present = attendance
        .where((item) => item.status == AttendanceStatus.present)
        .length;
    final strongest = grades.isEmpty ? 'No grades yet' : grades.first.subject;
    final lowest = grades.isEmpty ? 'No grades yet' : grades.last.subject;
    final behaviorCount = data.behaviorReports
        .where(
          (item) =>
              item.studentId == student.id &&
              item.severity != BehaviorSeverity.low,
        )
        .length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const PageIntro(
          eyebrow: 'Term 1 · preview',
          title: 'A quick summary',
          subtitle: 'A plain-language view of the records currently available.',
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Text(
                  '${student.name.split(' ').first} has an average score of ${average.toStringAsFixed(0)}% across ${grades.length} recorded subjects. ${strongest == lowest ? '' : 'The strongest result is in $strongest, while $lowest may need extra practice. '}Attendance shows $present present day${present == 1 ? '' : 's'} in the records shown. ${behaviorCount == 0 ? 'There are no high-priority behavior concerns recorded.' : 'There are $behaviorCount behavior note(s) to review with the teacher.'}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                const Chip(
                  avatar: Icon(Icons.auto_awesome, size: 17),
                  label: Text('Template summary · sample data'),
                ),
                Text(
                  'This demo summary is generated from sample records. A hosted AI summary is planned for a later milestone; this is not an official school report.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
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
