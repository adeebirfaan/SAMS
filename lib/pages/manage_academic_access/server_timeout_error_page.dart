import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../routes/route_names.dart';

// ServerTimeoutErrorPage [PKG-SAMS-002-002]
// SDD Algorithm:
// 1. DisplayServerError() — show connection failure message
// 2. displayErrorMessage() — render AppStrings.serverTimeoutMessage
// 3. MapsToLogin() — 'Return to Login' clears navigation stack
// Security fail-safe: blocks academic access when Treasury DB is unreachable
class ServerTimeoutErrorPage extends StatelessWidget {
  const ServerTimeoutErrorPage({super.key});

  @override
  Widget build(BuildContext context) {
    // SDD: DisplayServerError()
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Server error icon
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppTheme.warningAmber.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: AppTheme.warningAmber.withOpacity(0.4),
                      width: 2),
                ),
                child: const Icon(
                  Icons.cloud_off_outlined,
                  size: 44,
                  color: AppTheme.warningAmber,
                ),
              ),
              const SizedBox(height: 28),

              const Text(
                'Connection Error',
                style: AppTheme.heading2,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // SDD: displayErrorMessage()
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.warningAmber.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppTheme.warningAmber.withOpacity(0.3)),
                ),
                child: const Text(
                  AppStrings.serverTimeoutMessage,
                  style: AppTheme.bodySecondary,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),

              const Text(
                'Academic access has been blocked as a security measure '
                'until your financial clearance can be verified.',
                style: AppTheme.caption,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),

              // Retry — re-navigates to splash to re-attempt session check
              ElevatedButton.icon(
                style: AppTheme.primaryButtonStyle,
                icon: const Icon(Icons.refresh_outlined),
                label: const Text('Retry'),
                onPressed: () => context.go(RouteNames.splash),
              ),
              const SizedBox(height: 12),

              // SDD: MapsToLogin()
              OutlinedButton(
                style: AppTheme.secondaryButtonStyle,
                onPressed: () => context.go(RouteNames.login),
                child: const Text('Return to Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
