// AttendanceErrorPage [PKG-SAMS-006-008]
// Displayed when attendance validation or recording fails.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class AttendanceErrorPage extends StatelessWidget {
  final int userID;
  final String fullName;
  final String? message;

  const AttendanceErrorPage({
    super.key,
    required this.userID,
    required this.fullName,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.gpp_bad_outlined,
                  color: AppTheme.errorRed, size: 72),
              const SizedBox(height: 24),
              const Text('Attendance Error',
                  style: AppTheme.heading2, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                message ??
                    'An error occurred during attendance check-in. '
                        'Please try again.',
                style: AppTheme.bodySecondary,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                style: AppTheme.primaryButtonStyle.copyWith(
                  minimumSize:
                      const WidgetStatePropertyAll(Size(220, 48)),
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
                onPressed: () => context.go(
                  RouteNames.attendanceCheckIn,
                  extra: {'userID': userID, 'fullName': fullName},
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: AppTheme.secondaryButtonStyle.copyWith(
                  minimumSize:
                      const WidgetStatePropertyAll(Size(220, 48)),
                ),
                onPressed: () => context.go(
                  RouteNames.studentDashboard,
                  extra: {'userID': userID, 'fullName': fullName},
                ),
                child: const Text('Back to Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
