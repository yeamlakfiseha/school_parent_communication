// Generated with Claude, updated with Antigravity (Gemini 4 Hydrogen (High)), reviewed by Tamirat Petros

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/widgets/parent_link_widgets.dart';
import '../../qr_scanner/domain/camera_scanner_service.dart';
import '../../qr_scanner/presentation/qr_scanner_providers.dart';
import '../../school_data/domain/school_record.dart';
import '../../school_data/presentation/school_data_provider.dart';
import '../../school_data/presentation/school_data_state.dart';
import '../../students/domain/student.dart';
import '../../students/presentation/students_provider.dart';

class TeacherHomeScreen extends ConsumerWidget {
  const TeacherHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schoolData = ref.watch(schoolDataProvider);
    final unavailable = schoolDataUnavailable(ref, schoolData);
    if (unavailable != null) return unavailable;
    final state = schoolData.requireValue;
    final students =
        ref.watch(studentsProvider).asData?.value ?? const <Student>[];
    final today = DateTime.now();
    final todayRecords = state.attendance
        .where(
          (record) =>
              record.date.year == today.year &&
              record.date.month == today.month &&
              record.date.day == today.day,
        )
        .toList();
    final present = todayRecords
        .where((item) => item.status == AttendanceStatus.present)
        .length;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const PageIntro(
          eyebrow: 'Teacher workspace',
          title: 'Your class',
          subtitle: 'Homeroom · Grades 7 and 8',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Present today',
                  value: '$present',
                  icon: Icons.check_circle_outline,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Students',
                  value: '${students.length}',
                  icon: Icons.groups_outlined,
                ),
              ),
            ],
          ),
        ),
        SectionHeading(
          'Attendance · ${shortDate(today)}',
          trailing: TextButton.icon(
            onPressed: () => context.go(AppRoutes.qrScanner),
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Check-in'),
          ),
        ),
        for (final student in students)
          _StudentAttendanceRow(
            studentId: student.id,
            name: student.name,
            detail: '${student.grade} · Section ${student.section}',
          ),
        const SectionHeading('Quick actions'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => context.go(AppRoutes.reportEntry),
                icon: const Icon(Icons.add_chart),
                label: const Text('Add grade or note'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go(AppRoutes.qrScanner),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Student check-in'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StudentAttendanceRow extends ConsumerWidget {
  const _StudentAttendanceRow({
    required this.studentId,
    required this.name,
    required this.detail,
  });

  final String studentId;
  final String name;
  final String detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schoolData = ref.watch(schoolDataProvider);
    final unavailable = schoolDataUnavailable(ref, schoolData);
    if (unavailable != null) return unavailable;
    final state = schoolData.requireValue;
    final today = DateTime.now();
    final record = state.attendance
        .where(
          (item) =>
              item.studentId == studentId &&
              item.date.year == today.year &&
              item.date.month == today.month &&
              item.date.day == today.day,
        )
        .firstOrNull;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(detail, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 6),
            SegmentedButton<AttendanceStatus>(
              segments: const [
                ButtonSegment(
                  value: AttendanceStatus.present,
                  label: Text('Present'),
                ),
                ButtonSegment(
                  value: AttendanceStatus.absent,
                  label: Text('Absent'),
                ),
                ButtonSegment(
                  value: AttendanceStatus.late,
                  label: Text('Late'),
                ),
              ],
              selected: {record?.status ?? AttendanceStatus.present},
              showSelectedIcon: false,
              onSelectionChanged: (values) async {
                try {
                  await ref
                      .read(schoolDataProvider.notifier)
                      .setAttendance(studentId, values.first);
                } catch (_) {
                  if (!context.mounted) return;
                  _showMessage(context, 'Could not save attendance.');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ReportEntryScreen extends ConsumerStatefulWidget {
  const ReportEntryScreen({super.key});

  @override
  ConsumerState<ReportEntryScreen> createState() => _ReportEntryScreenState();
}

class _ReportEntryScreenState extends ConsumerState<ReportEntryScreen> {
  var _isGrade = true;
  String? _studentId;
  final _subject = TextEditingController(text: 'Mathematics');
  final _score = TextEditingController();
  final _description = TextEditingController();
  var _severity = BehaviorSeverity.low;

  @override
  void dispose() {
    _subject.dispose();
    _score.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final students =
        ref.watch(studentsProvider).asData?.value ?? const <Student>[];
    final selectedStudentId =
        students.any((student) => student.id == _studentId)
        ? _studentId
        : (students.isNotEmpty ? students.first.id : null);

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        const PageIntro(
          eyebrow: 'Class records',
          title: 'Add a report',
          subtitle: 'Share a timely update with a student’s family.',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: true,
                label: Text('Grade'),
                icon: Icon(Icons.school_outlined),
              ),
              ButtonSegment(
                value: false,
                label: Text('Behavior'),
                icon: Icon(Icons.favorite_border),
              ),
            ],
            selected: {_isGrade},
            onSelectionChanged: (value) =>
                setState(() => _isGrade = value.first),
            showSelectedIcon: false,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: selectedStudentId,
                    decoration: const InputDecoration(labelText: 'Student'),
                    items: [
                      for (final student in students)
                        DropdownMenuItem(
                          value: student.id,
                          child: Text(
                            student.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _studentId = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  if (_isGrade) ...[
                    TextField(
                      controller: _subject,
                      decoration: const InputDecoration(
                        labelText: 'Subject',
                        prefixIcon: Icon(Icons.menu_book_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _score,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Score',
                        suffixText: '%',
                        prefixIcon: Icon(Icons.percent),
                      ),
                    ),
                  ] else ...[
                    TextField(
                      controller: _description,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'What happened?',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.notes),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<BehaviorSeverity>(
                      initialValue: _severity,
                      decoration: const InputDecoration(labelText: 'Severity'),
                      items: [
                        for (final level in BehaviorSeverity.values)
                          DropdownMenuItem(
                            value: level,
                            child: Text(
                              level.name[0].toUpperCase() +
                                  level.name.substring(1),
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _severity = value);
                      },
                    ),
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: selectedStudentId == null
                          ? null
                          : () async {
                              if (_isGrade) {
                                final score = double.tryParse(_score.text);
                                if (_subject.text.trim().isEmpty ||
                                    score == null ||
                                    score < 0 ||
                                    score > 100) {
                                  _showMessage(
                                    context,
                                    'Enter a subject and score from 0 to 100.',
                                  );
                                  return;
                                }
                                try {
                                  await ref
                                      .read(schoolDataProvider.notifier)
                                      .addGrade(
                                        studentId: selectedStudentId,
                                        subject: _subject.text.trim(),
                                        score: score,
                                      );
                                } catch (_) {
                                  if (!context.mounted) return;
                                  _showMessage(
                                    context,
                                    'Could not save grade.',
                                  );
                                  return;
                                }
                                if (!context.mounted) return;
                                _score.clear();
                              } else {
                                if (_description.text.trim().isEmpty) {
                                  _showMessage(
                                    context,
                                    'Add a short description first.',
                                  );
                                  return;
                                }
                                try {
                                  await ref
                                      .read(schoolDataProvider.notifier)
                                      .addBehavior(
                                        studentId: selectedStudentId,
                                        description: _description.text.trim(),
                                        severity: _severity,
                                      );
                                } catch (_) {
                                  if (!context.mounted) return;
                                  _showMessage(
                                    context,
                                    'Could not save behavior note.',
                                  );
                                  return;
                                }
                                if (!context.mounted) return;
                                _description.clear();
                              }
                              if (!context.mounted) return;
                              _showMessage(
                                context,
                                _isGrade
                                    ? 'Grade added to the sample records.'
                                    : 'Behavior note added to the sample records.',
                              );
                            },
                      icon: const Icon(Icons.check),
                      label: const Text('Save report'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'This milestone stores updates in memory on this device only.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key});

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen> {
  String? _studentId;
  var _checkedIn = true;
  CameraPermissionOutcome? _permissionOutcome;
  var _requestingPermission = false;
  var _processingScan = false;
  String? _scanFeedback;
  String? _lastScannedRaw;

  Future<void> _requestCamera() async {
    setState(() {
      _requestingPermission = true;
      _scanFeedback = null;
      _lastScannedRaw = null;
    });
    final outcome = await ref
        .read(cameraScannerServiceProvider)
        .requestPermission();
    if (!mounted) return;
    setState(() {
      _permissionOutcome = outcome;
      _requestingPermission = false;
    });
  }

  Future<void> _openSettings() async {
    await ref.read(cameraScannerServiceProvider).openAppSettings();
  }

  Future<void> _handleCodeDetected(
    String rawValue,
    List<Student> students,
  ) async {
    if (_processingScan || rawValue == _lastScannedRaw) return;
    final matchedId = parseStudentIdFromQr(rawValue, students);
    if (matchedId == null) {
      setState(() {
        _lastScannedRaw = rawValue;
        _scanFeedback =
            'Unrecognized QR code "$rawValue". Select the student manually below.';
      });
      return;
    }

    setState(() {
      _processingScan = true;
      _lastScannedRaw = rawValue;
      _studentId = matchedId;
      _scanFeedback = null;
    });

    final studentName = students
        .firstWhere((s) => s.id == matchedId)
        .name;
    try {
      await ref.read(schoolDataProvider.future);
      await ref
          .read(schoolDataProvider.notifier)
          .recordCheckIn(matchedId, checkedIn: _checkedIn);
      if (!mounted) return;
      final actionLabel = _checkedIn ? 'Check-in' : 'Check-out';
      setState(() {
        _scanFeedback = '$actionLabel recorded for $studentName.';
      });
      _showMessage(context, '$actionLabel recorded for $studentName.');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _lastScannedRaw = null;
        _scanFeedback = 'Could not save check-in record for $studentName.';
      });
      _showMessage(context, 'Could not save check-in record.');
    } finally {
      if (mounted) setState(() => _processingScan = false);
    }
  }

  Widget _buildScannerArea(
    BuildContext context,
    List<Student> students,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final outcome = _permissionOutcome;

    if (_requestingPermission) {
      return Container(
        height: 220,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const CircularProgressIndicator(),
      );
    }

    if (outcome == CameraPermissionOutcome.granted ||
        outcome == CameraPermissionOutcome.limited) {
      final previewBuilder = ref.watch(qrPreviewBuilderProvider);
      return Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 220,
              width: double.infinity,
              child: previewBuilder(
                context,
                (raw) => _handleCodeDetected(raw, students),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            cameraPermissionMessage(outcome!),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (outcome == CameraPermissionOutcome.limited) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _openSettings,
              icon: const Icon(Icons.settings_outlined),
              label: const Text('Open settings'),
            ),
          ],
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => setState(() {
              _permissionOutcome = null;
              _lastScannedRaw = null;
            }),
            icon: const Icon(Icons.videocam_off_outlined),
            label: const Text('Stop camera'),
          ),
        ],
      );
    }

    final icon = switch (outcome) {
      CameraPermissionOutcome.denied => Icons.no_photography_outlined,
      CameraPermissionOutcome.permanentlyDenied => Icons.lock_outline,
      CameraPermissionOutcome.restricted => Icons.policy_outlined,
      CameraPermissionOutcome.unavailable => Icons.videocam_off_outlined,
      _ => Icons.qr_code_2,
    };

    return Column(
      children: [
        Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            icon,
            size: 96,
            color: outcome == null ? scheme.primary : scheme.error,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          outcome == null
              ? 'Scan a student ID QR code with the camera.'
              : cameraPermissionMessage(outcome),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        if (outcome == CameraPermissionOutcome.permanentlyDenied)
          FilledButton.icon(
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
            label: const Text('Open settings'),
          )
        else if (outcome == CameraPermissionOutcome.denied)
          FilledButton.icon(
            onPressed: _requestCamera,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          )
        else if (outcome == null)
          FilledButton.icon(
            onPressed: _requestCamera,
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Enable camera'),
          ),
        if (outcome == CameraPermissionOutcome.permanentlyDenied)
          TextButton(
            onPressed: _requestCamera,
            child: const Text('Check again'),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final students =
        ref.watch(studentsProvider).asData?.value ?? const <Student>[];
    final selectedStudentId =
        students.any((student) => student.id == _studentId)
        ? _studentId
        : (students.isNotEmpty ? students.first.id : null);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const PageIntro(
          eyebrow: 'Arrival log',
          title: 'Student check-in',
          subtitle:
              'Scan a student ID QR code or pick a student manually if the code is unreadable.',
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  _buildScannerArea(context, students),
                  if (_scanFeedback != null) ...[
                    const SizedBox(height: 12),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _scanFeedback!,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 12),
                  const Text(
                    'Manual fallback (if the QR code is unreadable):',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedStudentId,
                    decoration: const InputDecoration(labelText: 'Student'),
                    items: [
                      for (final student in students)
                        DropdownMenuItem(
                          value: student.id,
                          child: Text(student.name),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _studentId = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Check in')),
                      ButtonSegment(value: false, label: Text('Check out')),
                    ],
                    selected: {_checkedIn},
                    onSelectionChanged: (value) => setState(() {
                      _checkedIn = value.first;
                      _lastScannedRaw = null;
                    }),
                    showSelectedIcon: false,
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: selectedStudentId == null
                          ? null
                          : () async {
                              try {
                                await ref.read(schoolDataProvider.future);
                                await ref
                                    .read(schoolDataProvider.notifier)
                                    .recordCheckIn(
                                      selectedStudentId,
                                      checkedIn: _checkedIn,
                                    );
                              } catch (_) {
                                if (!context.mounted) return;
                                _showMessage(
                                  context,
                                  'Could not save check-in record.',
                                );
                                return;
                              }
                              if (!context.mounted) return;
                              _showMessage(context, 'Check-in record added.');
                            },
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('Record scan'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

void _showMessage(BuildContext context, String message) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(message)));
