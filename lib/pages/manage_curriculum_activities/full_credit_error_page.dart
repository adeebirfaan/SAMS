// FullCreditErrorPage [PKG-SAMS-005-010]
// Displayed when student has reached the maximum curriculum activity limit.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class FullCreditErrorPage extends StatelessWidget {
  final int userID;
  final String fullName;

  const FullCreditErrorPage({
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
              const Icon(Icons.workspace_premium_outlined,
                  color: AppTheme.accentTeal, size: 72),
              const SizedBox(height: 24),
              const Text('Maximum Activities Reached',
                  style: AppTheme.heading2, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text(
                'You have already reached the maximum number of curriculum '
                'activities allowed per semester (4 activities).',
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
                  RouteNames.curriculumRecord,
                  extra: {'userID': userID, 'fullName': fullName},
                ),
                child: const Text('View My Records'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
