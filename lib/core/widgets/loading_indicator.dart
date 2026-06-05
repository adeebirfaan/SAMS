import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

// LoadingIndicator [PKG-SAMS-001-004]
// SDD: DisplayLoading() — Renders visual loading spinner during async ops.
// Used by LoginPage, RegisterPage, SplashPage, and all controller calls.
class LoadingIndicator extends StatelessWidget {
  final String? message;
  const LoadingIndicator({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    // SDD: DisplayLoading()
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.backgroundSecondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppTheme.accentTeal),
                strokeWidth: 3,
              ),
              if (message != null) ...[
                const SizedBox(height: 16),
                Text(message!, style: AppTheme.bodySecondary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Helper to overlay LoadingIndicator on top of any widget tree
class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final String? message;
  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(child: LoadingIndicator(message: message)),
      ],
    );
  }
}
