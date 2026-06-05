// AttendanceSuccessPage [PKG-SAMS-006-005]
// Shown when attendance has been successfully recorded.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class AttendanceSuccessPage extends StatelessWidget {
  final int userID;
  final String fullName;

  const AttendanceSuccessPage({
    super.key,
    required this.userID,
    required this.fullName,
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
              const Icon(Icons.check_circle_outline,
                  color: AppTheme.successGreen, size: 80),
              const SizedBox(height: 24),
              const Text('Attendance Recorded!',
                  style: AppTheme.heading2, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text(
                'Your attendance has been successfully submitted.',
                style: AppTheme.bodySecondary,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                style: AppTheme.primaryButtonStyle.copyWith(
                  minimumSize:
                      const WidgetStatePropertyAll(Size(220, 48)),
                ),
                icon: const Icon(Icons.list_alt_outlined),
                label: const Text('View My Records'),
                onPressed: () => context.go(
                  RouteNames.attendanceRecord,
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
