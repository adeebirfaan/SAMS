// ConfirmAttendancePage [PKG-SAMS-006-006]
// SDD Algorithm:
// 1. DisplayConfirmation() — show code + GPS result summary
// 2. recordAttendance() — call controller to save record
// 3. IF success: MapsToAttendanceSuccess()
// 4. IF error: MapsToAttendanceError()
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/attendance_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class ConfirmAttendancePage extends StatefulWidget {
  final int userID;
  final String fullName;
  final int subjectID;
  final String enteredCode;
  final bool locationVerified;

  const ConfirmAttendancePage({
    super.key,
    required this.userID,
    required this.fullName,
    required this.subjectID,
    required this.enteredCode,
    required this.locationVerified,
  });

  @override
  State<ConfirmAttendancePage> createState() =>
      _ConfirmAttendancePageState();
}

class _ConfirmAttendancePageState extends State<ConfirmAttendancePage> {
  final _controller = AttendanceController();
  bool _submitting = false;

  Future<void> _confirm() async {
    setState(() => _submitting = true);
    try {
      // SDD: recordAttendance() — lecturerID not available at check-in;
      // using 0 as placeholder (production: resolve from subjectID mapping)
      await _controller.recordAttendance(
        studentID: widget.userID,
        subjectID: widget.subjectID,
        lecturerID: 0,
        attendanceCode: widget.enteredCode,
      );
      if (mounted) {
        context.go(
          RouteNames.attendanceSuccess,
          extra: {'userID': widget.userID, 'fullName': widget.fullName},
        );
      }
    } catch (e) {
      setState(() => _submitting = false);
      if (mounted) {
        context.go(
          RouteNames.attendanceError,
          extra: {
            'userID': widget.userID,
            'fullName': widget.fullName,
            'message': 'Failed to record attendance. Please try again.',
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Confirm Attendance'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _submitting
              ? null
              : () => context.go(
                    RouteNames.attendanceCheckIn,
                    extra: {
                      'userID': widget.userID,
                      'fullName': widget.fullName,
                    },
                  ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            const Icon(Icons.how_to_reg_outlined,
                color: AppTheme.accentTeal, size: 64),
            const SizedBox(height: 24),
            const Text('Ready to Record',
                style: AppTheme.heading2, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Text(
              'All checks passed. Confirm to record your attendance.',
              style: AppTheme.bodySecondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Verification checklist
            const _CheckRow(
                icon: Icons.code_outlined,
                label: 'Code validated',
                ok: true),
            const SizedBox(height: 8),
            _CheckRow(
                icon: Icons.location_on_outlined,
                label: 'Location within campus',
                ok: widget.locationVerified),
            const Spacer(),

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
                  : const Text('Record Attendance'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: AppTheme.secondaryButtonStyle,
              onPressed: _submitting
                  ? null
                  : () => context.go(
                        RouteNames.studentDashboard,
                        extra: {
                          'userID': widget.userID,
                          'fullName': widget.fullName,
                        },
                      ),
              child: const Text('Cancel'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool ok;

  const _CheckRow(
      {required this.icon, required this.label, required this.ok});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.backgroundSecondary,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderColor, width: 0.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.textHint, size: 18),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppTheme.bodyPrimary)),
          Icon(
            ok ? Icons.check_circle : Icons.cancel_outlined,
            color: ok ? AppTheme.successGreen : AppTheme.errorRed,
            size: 20,
          ),
        ],
      ),
    );
  }
}
