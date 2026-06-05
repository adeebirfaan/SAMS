// ActivityFullErrorPage [PKG-SAMS-005-008]
// Displayed when activity has reached max slot capacity.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class ActivityFullErrorPage extends StatelessWidget {
  final int userID;
  final String fullName;

  const ActivityFullErrorPage({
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
              const Icon(Icons.event_busy_outlined,
                  color: AppTheme.errorRed, size: 72),
              const SizedBox(height: 24),
              const Text('Activity Full',
                  style: AppTheme.heading2, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text(
                'This activity has reached its maximum slot capacity. '
                'Please choose another activity.',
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
