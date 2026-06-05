// SubjectErrorPage [PKG-SAMS-004-005]
// Shown when a subject record is not found or system access fails.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class SubjectErrorPage extends StatelessWidget {
  final int userID;
  final String fullName;
  final String? message;

  const SubjectErrorPage({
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
              const Icon(Icons.error_outline,
                  color: AppTheme.errorRed, size: 72),
              const SizedBox(height: 24),
              const Text('Subject Record Error',
                  style: AppTheme.heading2, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                message ??
                    'The subject record could not be found or accessed.',
                style: AppTheme.bodySecondary,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                style: AppTheme.primaryButtonStyle.copyWith(
                  minimumSize:
                      const WidgetStatePropertyAll(Size(200, 48)),
                ),
                onPressed: () => context.go(
                  RouteNames.subjectMonitoring,
                  extra: {'userID': userID, 'fullName': fullName},
                ),
                child: const Text('Back to Monitoring'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
