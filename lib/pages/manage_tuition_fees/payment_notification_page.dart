// PaymentNotificationPage [PKG-SAMS-007-005]
// SDD Algorithm:
// 1. DisplayNotificationInterface() — Treasury/Registrar initiates reminders
// 2. generatePaymentNotification() → detail page for batch notification
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class PaymentNotificationPage extends StatelessWidget {
  final int userID;
  final String fullName;

  const PaymentNotificationPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Payment Notifications'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.treasuryDashboard,
            extra: {'userID': userID, 'fullName': fullName},
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.notifications_active_outlined,
                color: AppTheme.accentTeal, size: 48),
            const SizedBox(height: 16),
            const Text('Payment Reminders', style: AppTheme.heading2),
            const SizedBox(height: 8),
            const Text(
              'Send tuition fee payment reminders to students '
              'with outstanding balances.',
              style: AppTheme.bodySecondary,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              style: AppTheme.primaryButtonStyle,
              icon: const Icon(Icons.send_outlined),
              label: const Text('View Outstanding Students'),
              // SDD: generatePaymentNotification() → notificationDetail
              onPressed: () => context.go(
                RouteNames.paymentNotificationDetail,
                extra: {'userID': userID, 'fullName': fullName},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
