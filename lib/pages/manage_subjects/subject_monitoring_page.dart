// SubjectMonitoringPage [PKG-SAMS-004-002]
// SDD Algorithm:
// 1. DisplaySubjectMonitoring() — show search interface for admin
// 2. searchStudentRecord() — query by student ID
// 3. ShowStudentSubjectRecord() → studentSubjectRecord page
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class SubjectMonitoringPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const SubjectMonitoringPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<SubjectMonitoringPage> createState() =>
      _SubjectMonitoringPageState();
}

class _SubjectMonitoringPageState extends State<SubjectMonitoringPage> {
  final _searchCtrl = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _search() {
    final input = _searchCtrl.text.trim();
    if (input.isEmpty) {
      setState(() => _errorText = 'Please enter a Student ID');
      return;
    }
    final studentID = int.tryParse(input);
    if (studentID == null) {
      setState(() => _errorText = 'Student ID must be a number');
      return;
    }
    setState(() => _errorText = null);
    // SDD: searchStudentRecord() → studentSubjectRecord
    context.go(
      RouteNames.studentSubjectRecord,
      extra: {
        'studentID': studentID,
        'userID': widget.userID,
        'fullName': widget.fullName,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Subject Monitoring'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.facultyRegistrarDashboard,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Search Student Records', style: AppTheme.heading2),
            const SizedBox(height: 8),
            const Text(
              'Enter a Student ID to view their registered subjects.',
              style: AppTheme.bodySecondary,
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _searchCtrl,
              style: AppTheme.bodyPrimary,
              keyboardType: TextInputType.number,
              decoration: AppTheme.inputDecoration(
                'Student ID',
                hint: 'e.g. 1001',
              ).copyWith(
                errorText: _errorText,
                prefixIcon: const Icon(Icons.person_search_outlined,
                    color: AppTheme.textHint),
              ),
              onSubmitted: (_) => _search(),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: AppTheme.primaryButtonStyle,
              icon: const Icon(Icons.search),
              label: const Text('Search'),
              onPressed: _search,
            ),
          ],
        ),
      ),
    );
  }
}
