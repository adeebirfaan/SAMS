// ScheduleConflictErrorPage [PKG-SAMS-005-009]
// Notifies student when selected activity conflicts with existing schedule.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class ScheduleConflictErrorPage extends StatelessWidget {
  final int userID;
  final String fullName;

  const ScheduleConflictErrorPage({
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
              const Icon(Icons.schedule_outlined,
                  color: AppTheme.warningAmber, size: 72),
              const SizedBox(height: 24),
              const Text('Schedule Conflict',
                  style: AppTheme.heading2, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text(
                'This activity overlaps with an existing schedule. '
                'Please select an activity with a different date or time.',
                style: AppTheme.bodySecondary,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                style: AppTheme.primaryButtonStyle.copyWith(
                  minimumSize:
                      const WidgetStatePropertyAll(Size(220, 48)),
                ),
                onPressed: () => context.go(
                  RouteNames.curriculumActivityList,
                  extra: {'userID': userID, 'fullName': fullName},
                ),
                child: const Text('Browse Activities'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
