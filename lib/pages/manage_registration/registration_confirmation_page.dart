// RegistrationConfirmationPage [PKG-SAMS-003-003]
// SDD Algorithm:
// 1. DisplayConfirmation() — show selected subjects summary
// 2. confirmRegistration() — call registerSubjects() on confirm
// 3. IF success: → registrationStatus
// 4. IF error: show ErrorDialog
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/registration_controller.dart';
import '../../models/subject.dart';
import '../../core/constants/app_theme.dart';
import '../../core/widgets/error_dialog.dart';
import '../../routes/route_names.dart';

class RegistrationConfirmationPage extends StatefulWidget {
  final int userID;
  final String fullName;
  final List<int> selectedSubjectIDs;
  final List<Subject> subjects;

  const RegistrationConfirmationPage({
    super.key,
    required this.userID,
    required this.fullName,
    required this.selectedSubjectIDs,
    required this.subjects,
  });

  @override
  State<RegistrationConfirmationPage> createState() =>
      _RegistrationConfirmationPageState();
}

class _RegistrationConfirmationPageState
    extends State<RegistrationConfirmationPage> {
  final _controller = RegistrationController();
  bool _submitting = false;

  Future<void> _confirm() async {
    setState(() => _submitting = true);
    try {
      // SDD: confirmRegistration() → registerSubjects()
      await _controller.registerSubjects(
        studentID: widget.userID,
        selectedSubjectIDs: widget.selectedSubjectIDs,
      );
      if (mounted) {
        context.go(
          RouteNames.registrationStatus,
          extra: {'userID': widget.userID, 'fullName': widget.fullName},
        );
      }
    } catch (e) {
      setState(() => _submitting = false);
      if (mounted) {
        ErrorDialog.show(
          context,
          title: 'Registration Failed',
          message: e.toString().replaceAll('Exception: ', ''),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalCredits = widget.subjects
        .fold<int>(0, (sum, s) => sum + s.creditHour);

    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Confirm Registration'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _submitting
              ? null
              : () => context.go(
                    RouteNames.subjectSelection,
                    extra: {
                      'userID': widget.userID,
                      'fullName': widget.fullName,
                    },
                  ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Review Your Selection', style: AppTheme.heading2),
            const SizedBox(height: 4),
            const Text(
              'Please confirm the subjects below before submitting.',
              style: AppTheme.bodySecondary,
            ),
            const SizedBox(height: 20),

            // Subject list
            ...widget.subjects.map((s) => _SubjectSummaryCard(subject: s)),

            const SizedBox(height: 16),

            // Total credits
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.backgroundSecondary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.accentTeal, width: 0.8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Credit Hours', style: AppTheme.heading3),
                  Text(
                    '$totalCredits hours',
                    style: AppTheme.heading3
                        .copyWith(color: AppTheme.accentTeal),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // SDD: confirmRegistration() button
            ElevatedButton(
              style: AppTheme.primaryButtonStyle,
              onPressed: _submitting ? null : _confirm,
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.backgroundPrimary)),
                    )
                  : const Text('Confirm Registration'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: AppTheme.secondaryButtonStyle,
              onPressed: _submitting
                  ? null
                  : () => context.go(
                        RouteNames.subjectSelection,
                        extra: {
                          'userID': widget.userID,
                          'fullName': widget.fullName,
                        },
                      ),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectSummaryCard extends StatelessWidget {
  final Subject subject;
  const _SubjectSummaryCard({required this.subject});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.backgroundSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor, width: 0.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.book_outlined,
              color: AppTheme.accentTeal, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subject.subjectCode, style: AppTheme.caption),
                Text(subject.subjectName, style: AppTheme.heading3),
                Text(
                  '${subject.creditHour} credit hour(s)  '
                  '${subject.section != null ? '| Sec ${subject.section}' : ''}',
                  style: AppTheme.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
