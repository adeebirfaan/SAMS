import 'package:flutter/material.dart';
import '../constants/app_theme.dart';
import '../constants/app_strings.dart';

// NotificationWidget [PKG-SAMS-001-008]
// SDD: DisplayNotificationWidget() + checkAlertConditions() + dismissNotification()
// Displays real-time alerts and high-priority warnings such as the
// Week 5 unpaid tuition fee notice directly on the user's current interface.
class NotificationWidget extends StatefulWidget {
  final int userID;
  final String? paymentStatus;
  final String message;
  final Color? backgroundColor;
  final IconData icon;
  final VoidCallback? onActionTap;
  final String? actionLabel;

  const NotificationWidget({
    super.key,
    required this.userID,
    this.paymentStatus,
    required this.message,
    this.backgroundColor,
    this.icon = Icons.warning_amber_rounded,
    this.onActionTap,
    this.actionLabel,
  });

  // SDD: checkAlertConditions() — factory that checks payment status
  // and returns a NotificationWidget if an alert condition is met.
  static NotificationWidget? paymentAlert({
    required int userID,
    required String paymentStatus,
    required VoidCallback onPayNow,
  }) {
    if (paymentStatus == 'Unpaid' || paymentStatus == 'Partial') {
      return NotificationWidget(
        userID: userID,
        paymentStatus: paymentStatus,
        message: AppStrings.accessRestrictedMessage,
        backgroundColor: AppTheme.warningAmber.withOpacity(0.15),
        icon: Icons.payment_outlined,
        onActionTap: onPayNow,
        actionLabel: 'Pay Now',
      );
    }
    return null;
  }

  @override
  State<NotificationWidget> createState() => _NotificationWidgetState();
}

class _NotificationWidgetState extends State<NotificationWidget> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return const SizedBox.shrink();

    // SDD: DisplayNotificationWidget()
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: widget.backgroundColor ??
            AppTheme.warningAmber.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.warningAmber.withOpacity(0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(widget.icon, color: AppTheme.warningAmber, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.message,
                    style: AppTheme.bodySecondary
                        .copyWith(fontSize: 13)),
                if (widget.actionLabel != null) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: widget.onActionTap,
                    child: Text(
                      widget.actionLabel!,
                      style: const TextStyle(
                        color: AppTheme.accentTeal,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // SDD: dismissNotification()
          GestureDetector(
            onTap: () => setState(() => _dismissed = true),
            child: const Icon(Icons.close,
                color: AppTheme.textHint, size: 18),
          ),
        ],
      ),
    );
  }
}
