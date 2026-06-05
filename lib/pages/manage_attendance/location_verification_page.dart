// LocationVerificationPage [PKG-SAMS-006-004]
// SDD Algorithm:
// 1. DisplayVerifying() — loading state while GPS check runs
// 2. verifyStudentLocation() — call GPSLocationService via controller
// 3. IF within 500m: MapsToConfirmAttendance()
// 4. IF outside: MapsToAttendanceError()
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/attendance_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class LocationVerificationPage extends StatefulWidget {
  final int userID;
  final String fullName;
  final int subjectID;
  final String enteredCode;

  const LocationVerificationPage({
    super.key,
    required this.userID,
    required this.fullName,
    required this.subjectID,
    required this.enteredCode,
  });

  @override
  State<LocationVerificationPage> createState() =>
      _LocationVerificationPageState();
}

class _LocationVerificationPageState
    extends State<LocationVerificationPage> {
  final _controller = AttendanceController();

  @override
  void initState() {
    super.initState();
    // SDD: verifyStudentLocation()
    _verifyLocation();
  }

  Future<void> _verifyLocation() async {
    try {
      final isWithinCampus =
          await _controller.verifyStudentLocation();
      if (!mounted) return;

      if (isWithinCampus) {
        // SDD: MapsToConfirmAttendance()
        context.go(
          RouteNames.confirmAttendance,
          extra: {
            'userID': widget.userID,
            'fullName': widget.fullName,
            'subjectID': widget.subjectID,
            'enteredCode': widget.enteredCode,
            'locationVerified': true,
          },
        );
      } else {
        // SDD: MapsToAttendanceError() — outside campus
        context.go(
          RouteNames.attendanceError,
          extra: {
            'userID': widget.userID,
            'fullName': widget.fullName,
            'message': 'You are not within the campus area (500m radius). '
                'Please ensure you are on campus before checking in.',
          },
        );
      }
    } catch (e) {
      if (mounted) {
        context.go(
          RouteNames.attendanceError,
          extra: {
            'userID': widget.userID,
            'fullName': widget.fullName,
            'message': 'Location access failed. Please enable GPS and try again.',
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 56,
              height: 56,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppTheme.accentTeal),
              ),
            ),
            SizedBox(height: 24),
            Text('Verifying Location', style: AppTheme.heading3),
            SizedBox(height: 8),
            Text(
              'Checking your GPS position…\nPlease stay still.',
              style: AppTheme.bodySecondary,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
