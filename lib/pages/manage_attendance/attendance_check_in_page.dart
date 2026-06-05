// AttendanceCheckInPage [PKG-SAMS-006-002]
// SDD Algorithm:
// 1. DisplayCheckInForm() — student enters attendance code + subjectID
// 2. validateAttendanceCode() — call controller to validate code
// 3. IF valid: MapsToLocationVerification()
// 4. IF invalid: MapsToAttendanceError()
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/attendance_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class AttendanceCheckInPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const AttendanceCheckInPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<AttendanceCheckInPage> createState() =>
      _AttendanceCheckInPageState();
}

class _AttendanceCheckInPageState extends State<AttendanceCheckInPage> {
  final _controller = AttendanceController();
  final _codeCtrl = TextEditingController();
  final _subjectIDCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _validating = false;

  @override
  void dispose() {
    _codeCtrl.dispose();
    _subjectIDCtrl.dispose();
    super.dispose();
  }

  Future<void> _validate() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _validating = true);

    final code = _codeCtrl.text.trim();
    final subjectID = int.tryParse(_subjectIDCtrl.text.trim()) ?? 0;

    try {
      // SDD: validateAttendanceCode()
      final valid = await _controller.validateAttendanceCode(
        enteredCode: code,
        subjectID: subjectID,
      );
      if (!mounted) return;
      setState(() => _validating = false);

      if (valid) {
        // SDD: MapsToLocationVerification()
        context.go(
          RouteNames.locationVerification,
          extra: {
            'userID': widget.userID,
            'fullName': widget.fullName,
            'subjectID': subjectID,
            'enteredCode': code,
          },
        );
      } else {
        // SDD: MapsToAttendanceError()
        context.go(
          RouteNames.attendanceError,
          extra: {
            'userID': widget.userID,
            'fullName': widget.fullName,
            'message': 'Invalid or expired attendance code.',
          },
        );
      }
    } catch (_) {
      setState(() => _validating = false);
      if (mounted) {
        context.go(
          RouteNames.attendanceError,
          extra: {
            'userID': widget.userID,
            'fullName': widget.fullName,
            'message': 'Unable to validate code. Please check your connection.',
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
        title: const Text('Attendance Check-In'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.studentDashboard,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.qr_code_scanner_outlined,
                  color: AppTheme.accentTeal, size: 48),
              const SizedBox(height: 16),
              const Text('Enter Attendance Code', style: AppTheme.heading2),
              const SizedBox(height: 8),
              const Text(
                'Enter the code displayed by your lecturer.',
                style: AppTheme.bodySecondary,
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _subjectIDCtrl,
                style: AppTheme.bodyPrimary,
                keyboardType: TextInputType.number,
                decoration: AppTheme.inputDecoration('Subject ID',
                    hint: 'e.g. 101'),
                validator: (v) {
                  if (int.tryParse(v?.trim() ?? '') == null) {
                    return 'Enter a valid subject ID';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _codeCtrl,
                style: AppTheme.bodyPrimary.copyWith(
                    letterSpacing: 4, fontSize: 20),
                keyboardType: TextInputType.number,
                decoration: AppTheme.inputDecoration('Attendance Code',
                    hint: 'e.g. 123456'),
                textAlign: TextAlign.center,
                maxLength: 7,
                validator: (v) {
                  final stripped = v?.replaceAll(' ', '') ?? '';
                  if (stripped.length < 6) {
                    return 'Enter the full 6-digit code';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: AppTheme.primaryButtonStyle,
                icon: const Icon(Icons.verified_outlined),
                label: const Text('Verify Code'),
                onPressed: _validating ? null : _validate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
