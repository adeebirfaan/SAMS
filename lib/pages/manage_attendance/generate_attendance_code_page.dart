// GenerateAttendanceCodePage [PKG-SAMS-006-003]
// SDD Algorithm:
// 1. DisplayGenerateForm() — lecturer selects subject and expiry duration
// 2. generateAttendanceCode() — call controller; display generated code
// 3. MapsToAttendanceSession() — show session with code
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/attendance_controller.dart';
import '../../controllers/subject_controller.dart';
import '../../models/subject.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class GenerateAttendanceCodePage extends StatefulWidget {
  final int userID;
  final String fullName;

  const GenerateAttendanceCodePage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<GenerateAttendanceCodePage> createState() =>
      _GenerateAttendanceCodePageState();
}

class _GenerateAttendanceCodePageState
    extends State<GenerateAttendanceCodePage> {
  final _attendanceCtrl = AttendanceController();
  final _subjectCtrl = SubjectController();

  bool _loadingSubjects = true;
  bool _generating = false;
  List<Subject> _subjects = [];
  Subject? _selectedSubject;
  int _expiryMinutes = 15;

  final List<int> _expiryOptions = [5, 10, 15, 30, 60];

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    try {
      // Lecturers see all subjects for now (would filter by lecturer assignment in production)
      final subs = await _subjectCtrl.getStudentSubjects(widget.userID);
      if (mounted) {
        setState(() {
          _subjects = subs;
          _loadingSubjects = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingSubjects = false);
    }
  }

  Future<void> _generate() async {
    if (_selectedSubject == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select a subject.'),
            backgroundColor: AppTheme.errorRed),
      );
      return;
    }
    setState(() => _generating = true);
    try {
      // SDD: generateAttendanceCode()
      final code = await _attendanceCtrl.generateAttendanceCode(
        lecturerID: widget.userID,
        subjectID: _selectedSubject!.subjectID,
        expiryMinutes: _expiryMinutes,
      );
      if (mounted) {
        context.go(
          RouteNames.attendanceSession,
          extra: {
            'lecturerID': widget.userID,
            'fullName': widget.fullName,
            'subjectID': _selectedSubject!.subjectID,
            'subjectName': _selectedSubject!.subjectName,
            'code': code,
            'expiryMinutes': _expiryMinutes,
          },
        );
      }
    } catch (e) {
      setState(() => _generating = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Generate Attendance Code'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.lecturerDashboard,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
      ),
      body: _loadingSubjects
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Session Setup', style: AppTheme.heading2),
                  const SizedBox(height: 24),
                  DropdownButtonFormField<Subject>(
                    value: _selectedSubject,
                    style: AppTheme.bodyPrimary,
                    dropdownColor: AppTheme.backgroundTertiary,
                    decoration: AppTheme.inputDecoration('Select Subject'),
                    items: _subjects
                        .map((s) => DropdownMenuItem(
                              value: s,
                              child: Text(
                                  '${s.subjectCode} — ${s.subjectName}'),
                            ))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _selectedSubject = v),
                    hint: const Text('Choose a subject',
                        style: TextStyle(color: AppTheme.textHint)),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: _expiryMinutes,
                    style: AppTheme.bodyPrimary,
                    dropdownColor: AppTheme.backgroundTertiary,
                    decoration: AppTheme.inputDecoration('Code Valid For'),
                    items: _expiryOptions
                        .map((m) => DropdownMenuItem(
                              value: m,
                              child: Text('$m minutes'),
                            ))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _expiryMinutes = v ?? 15),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    style: AppTheme.primaryButtonStyle,
                    icon: const Icon(Icons.qr_code_outlined),
                    label: const Text('Generate Code'),
                    onPressed: _generating ? null : _generate,
                  ),
                ],
              ),
            ),
    );
  }
}
