// AcademicProgressPage [PKG-SAMS-004-001]
// SDD Algorithm:
// 1. DisplayAcademicProgress() — load student's registered subjects
// 2. retrieveAcademicSubjects() — query registrations → subjects
// 3. ShowSubjectList() — render list with status and credit info
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/subject_controller.dart';
import '../../models/subject.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class AcademicProgressPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const AcademicProgressPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<AcademicProgressPage> createState() => _AcademicProgressPageState();
}

class _AcademicProgressPageState extends State<AcademicProgressPage> {
  final _controller = SubjectController();
  bool _loading = true;
  List<Subject> _subjects = [];

  @override
  void initState() {
    super.initState();
    // SDD: retrieveAcademicSubjects()
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    try {
      final subjects = await _controller.getStudentSubjects(widget.userID);
      if (mounted) {
        setState(() {
          _subjects = subjects;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalCredits =
        _subjects.fold<int>(0, (sum, s) => sum + s.creditHour);

    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Academic Subjects'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.studentDashboard,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundSecondary,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.accentTeal, width: 0.8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.school_outlined,
                            color: AppTheme.accentTeal, size: 32),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_subjects.length} subject(s) registered',
                              style: AppTheme.heading3,
                            ),
                            Text(
                              'Total: $totalCredits credit hour(s)',
                              style: AppTheme.bodySecondary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Registered Subjects', style: AppTheme.heading3),
                  const SizedBox(height: 12),

                  if (_subjects.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 32),
                        child: Text(
                          'No subjects registered yet.',
                          style: AppTheme.bodySecondary,
                        ),
                      ),
                    )
                  else
                    ..._subjects.map((s) => _SubjectCard(subject: s)),
                ],
              ),
            ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final Subject subject;
  const _SubjectCard({required this.subject});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.accentTeal,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subject.subjectCode,
                    style: AppTheme.caption
                        .copyWith(color: AppTheme.accentTeal)),
                Text(subject.subjectName, style: AppTheme.heading3),
                Text(
                  '${subject.creditHour} credit hours'
                  '${subject.section != null ? ' · Sec ${subject.section}' : ''}'
                  '${subject.labGroup != null ? ' · Lab ${subject.labGroup}' : ''}',
                  style: AppTheme.caption,
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.successGreen.withAlpha(30),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              subject.subjectStatus ?? 'Available',
              style: const TextStyle(
                  color: AppTheme.successGreen,
                  fontSize: 11,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
