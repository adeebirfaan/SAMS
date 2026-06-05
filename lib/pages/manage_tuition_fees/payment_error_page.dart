// PaymentErrorPage [PKG-SAMS-007-007]
// Displayed when payment processing fails.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class PaymentErrorPage extends StatelessWidget {
  final int userID;
  final String fullName;
  final String? message;

  const PaymentErrorPage({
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
              const Icon(Icons.payment_outlined,
                  color: AppTheme.errorRed, size: 72),
              const SizedBox(height: 24),
              const Text('Payment Failed',
                  style: AppTheme.heading2, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                message ??
                    'An error occurred while processing your payment. '
                        'Please try again.',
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
                  RouteNames.tuitionDashboard,
                  extra: {'userID': userID, 'fullName': fullName},
                ),
                child: const Text('Back to Tuition Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
