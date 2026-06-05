// StudentSubjectRecordPage [PKG-SAMS-004-003]
// SDD Algorithm:
// 1. DisplayStudentSubjectRecord() — load subjects for a student
// 2. retrieveAcademicSubjects() — query by student ID
// 3. MapsToEditSubjectRecord() — admin can tap to edit a subject
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/subject_controller.dart';
import '../../models/subject.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class StudentSubjectRecordPage extends StatefulWidget {
  final int studentID;
  final int userID;
  final String fullName;

  const StudentSubjectRecordPage({
    super.key,
    required this.studentID,
    required this.userID,
    required this.fullName,
  });

  @override
  State<StudentSubjectRecordPage> createState() =>
      _StudentSubjectRecordPageState();
}

class _StudentSubjectRecordPageState
    extends State<StudentSubjectRecordPage> {
  final _controller = SubjectController();
  bool _loading = true;
  List<Subject> _subjects = [];

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    try {
      final subjects =
          await _controller.searchByStudentID(widget.studentID);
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
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: Text('Student #${widget.studentID} Records'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.subjectMonitoring,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : _subjects.isEmpty
              ? const Center(
                  child: Text('No subject records found.',
                      style: AppTheme.bodySecondary))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _subjects.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final subject = _subjects[index];
                    return ListTile(
                      tileColor: AppTheme.backgroundSecondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(
                            color: AppTheme.borderColor, width: 0.5),
                      ),
                      leading: const Icon(Icons.book_outlined,
                          color: AppTheme.accentTeal),
                      title: Text(
                        '${subject.subjectCode} — ${subject.subjectName}',
                        style: AppTheme.heading3,
                      ),
                      subtitle: Text(
                        '${subject.creditHour} credit hours · '
                        'Status: ${subject.subjectStatus ?? '-'}',
                        style: AppTheme.caption,
                      ),
                      trailing: const Icon(Icons.edit_outlined,
                          color: AppTheme.textHint, size: 20),
                      // SDD: MapsToEditSubjectRecord()
                      onTap: () => context.go(
                        RouteNames.editSubjectRecord,
                        extra: {
                          'subject': subject.toMap(),
                          'userID': widget.userID,
                          'fullName': widget.fullName,
                          'studentID': widget.studentID,
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
