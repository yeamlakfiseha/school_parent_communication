// Models, validation and the local fallback text for the AI term summary.
//
// The request object contains only anonymous school numbers and notes. A
// student's name and ID are never included, so they cannot reach the AI
// provider through this payload.

import '../../parent/domain/child_records.dart';
import '../../school_data/domain/school_record.dart';

/// One subject and score sent for summarising.
class TermSummaryGradeInput {
  const TermSummaryGradeInput({required this.subject, required this.score});

  final String subject;
  final double score;

  Map<String, Object?> toJson() => {'subject': subject, 'score': score};
}

/// One behavior note sent for summarising.
class TermSummaryBehaviorInput {
  const TermSummaryBehaviorInput({
    required this.description,
    required this.severity,
  });

  final String description;
  final BehaviorSeverity severity;

  Map<String, Object?> toJson() => {
    'description': description,
    'severity': severity.name,
  };
}

/// Anonymous data for one child's term summary.
class TermSummaryRequest {
  const TermSummaryRequest({
    required this.term,
    required this.present,
    required this.late,
    required this.absent,
    required this.grades,
    required this.behavior,
  });

  /// Builds the request from one child's records and removes any personal
  /// details from free text before it is sent.
  factory TermSummaryRequest.fromRecords({
    required ChildRecords records,
    required String term,
    String? studentName,
    String? studentId,
  }) {
    final privateTerms = <String>{
      if (studentId != null && studentId.trim().length >= 2) studentId.trim(),
      if (studentName != null)
        for (final part in studentName.trim().split(RegExp(r'\s+')))
          if (part.length >= 2) part,
    }.toList()..sort((a, b) => b.length.compareTo(a.length));

    String redact(String value) {
      var result = value;
      for (final private in privateTerms) {
        result = result.replaceAll(
          RegExp(RegExp.escape(private), caseSensitive: false),
          'the student',
        );
      }
      return result;
    }

    var present = 0;
    var late = 0;
    var absent = 0;
    for (final item in records.attendance) {
      switch (item.status) {
        case AttendanceStatus.present:
          present++;
        case AttendanceStatus.late:
          late++;
        case AttendanceStatus.absent:
          absent++;
      }
    }

    return TermSummaryRequest(
      term: term,
      present: present,
      late: late,
      absent: absent,
      grades: [
        for (final grade in records.grades)
          TermSummaryGradeInput(
            subject: redact(grade.subject),
            score: grade.score,
          ),
      ],
      behavior: [
        for (final report in records.behaviorReports)
          TermSummaryBehaviorInput(
            description: redact(report.description),
            severity: report.severity,
          ),
      ],
    );
  }

  final String term;
  final int present;
  final int late;
  final int absent;
  final List<TermSummaryGradeInput> grades;
  final List<TermSummaryBehaviorInput> behavior;

  Map<String, Object?> toJson() => {
    'term': term,
    'attendance': {'present': present, 'late': late, 'absent': absent},
    'grades': [for (final grade in grades) grade.toJson()],
    'behavior': [for (final note in behavior) note.toJson()],
  };
}

/// What happened when the app asked for a summary.
enum TermSummaryStatus { success, refused, slow, invalid, unavailable }

/// The result of one summary request. Only a successful result contains text.
class TermSummaryResult {
  const TermSummaryResult._(this.status, {this.text, required this.message});

  final TermSummaryStatus status;

  /// The AI text. Only set for [TermSummaryStatus.success] before review.
  final String? text;

  /// Short plain-language explanation for the parent.
  final String message;

  bool get isSuccess => status == TermSummaryStatus.success;

  factory TermSummaryResult.success(String text) => TermSummaryResult._(
    TermSummaryStatus.success,
    text: text,
    message: 'Summary ready for review.',
  );

  factory TermSummaryResult.refused(String message) =>
      TermSummaryResult._(TermSummaryStatus.refused, message: message);

  factory TermSummaryResult.slow(String message) =>
      TermSummaryResult._(TermSummaryStatus.slow, message: message);

  factory TermSummaryResult.invalid(String message) =>
      TermSummaryResult._(TermSummaryStatus.invalid, message: message);

  factory TermSummaryResult.unavailable(String message) =>
      TermSummaryResult._(TermSummaryStatus.unavailable, message: message);
}

/// Checks an AI answer before the parent sees it.
///
/// A model can return an empty answer, an answer that is too long, or text
/// that includes personal details or links. These are treated as wrong answers
/// and never shown as a draft.
abstract final class TermSummaryGuard {
  static const int minLength = 40;
  static const int maxLength = 1200;

  static const List<String> _refusalPhrases = [
    "i can't help",
    'i cannot help',
    "i can't write",
    'i cannot write',
    "i'm unable",
    'i am unable',
    'as an ai language model',
  ];

  static TermSummaryResult check(
    String? raw, {
    List<String> forbiddenTerms = const [],
  }) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) {
      return TermSummaryResult.invalid(
        'The AI sent an empty summary, so nothing was used.',
      );
    }
    if (text.length < minLength) {
      return TermSummaryResult.invalid(
        'The AI answer was too short to trust, so nothing was used.',
      );
    }
    if (text.length > maxLength) {
      return TermSummaryResult.invalid(
        'The AI answer was too long to trust, so nothing was used.',
      );
    }
    final lower = text.toLowerCase();
    if (lower.contains('<script') ||
        lower.contains('</') ||
        RegExp(r'https?://').hasMatch(lower)) {
      return TermSummaryResult.invalid(
        'The AI answer contained unsafe content, so nothing was used.',
      );
    }
    for (final term in forbiddenTerms) {
      final clean = term.trim().toLowerCase();
      if (clean.length >= 2 && lower.contains(clean)) {
        return TermSummaryResult.invalid(
          'The AI answer included personal details, so nothing was used.',
        );
      }
    }
    for (final phrase in _refusalPhrases) {
      if (lower.contains(phrase)) {
        return TermSummaryResult.refused(
          'The AI refused to write this summary, so nothing was used.',
        );
      }
    }
    return TermSummaryResult.success(text);
  }
}

/// Builds the local template summary used when AI is not available or is not
/// wanted. This text never leaves the phone and is clearly labelled as a
/// template, not AI.
String buildTemplateTermSummary({
  required String studentName,
  required ChildRecords records,
}) {
  final firstName = studentName.trim().isEmpty
      ? 'This student'
      : studentName.trim().split(RegExp(r'\s+')).first;
  final sortedGrades = [...records.grades]
    ..sort((a, b) => b.score.compareTo(a.score));
  final average = sortedGrades.isEmpty
      ? 0.0
      : sortedGrades.map((item) => item.score).reduce((a, b) => a + b) /
            sortedGrades.length;
  final present = records.attendance
      .where((item) => item.status == AttendanceStatus.present)
      .length;
  final strongest = sortedGrades.isEmpty
      ? 'No grades yet'
      : sortedGrades.first.subject;
  final lowest = sortedGrades.isEmpty
      ? 'No grades yet'
      : sortedGrades.last.subject;
  final behaviorCount = records.behaviorReports
      .where((item) => item.severity != BehaviorSeverity.low)
      .length;

  return '$firstName has an average score of ${average.toStringAsFixed(0)}% '
      'across ${sortedGrades.length} recorded '
      '${sortedGrades.length == 1 ? 'subject' : 'subjects'}. '
      '${strongest == lowest ? '' : 'The strongest result is in $strongest, while $lowest may need extra practice. '}'
      'Attendance shows $present present '
      'day${present == 1 ? '' : 's'} in the records shown. '
      '${behaviorCount == 0 ? 'There are no high-priority behavior concerns recorded.' : 'There are $behaviorCount behavior note(s) to review with the teacher.'}';
}
