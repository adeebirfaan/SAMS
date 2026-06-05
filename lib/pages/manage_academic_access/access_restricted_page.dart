import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../routes/route_names.dart';

// AccessRestrictedPage [PKG-SAMS-002-003]
// SDD Algorithm:
// 1. DisplayAccessRestricted() — render high-priority warning banner
// 2. displayRestrictionReason() — show unpaid fee message
// 3. MapsToPaymentModule() — 'Pay Now' button routes to tuition dashboard
// 4. MapsToLogin() — logout option clears session
class AccessRestrictedPage extends StatelessWidget {
  final int userID;
  final double outstandingAmount;
  final String restrictionReason;

  const AccessRestrictedPage({
    super.key,
    required this.userID,
    required this.outstandingAmount,
    required this.restrictionReason,
  });

  @override
  Widget build(BuildContext context) {
    // SDD: DisplayAccessRestricted()
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Warning icon
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppTheme.errorRed.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: AppTheme.errorRed.withOpacity(0.4),
                      width: 2),
                ),
                child: const Icon(
                  Icons.lock_outline,
                  size: 44,
                  color: AppTheme.errorRed,
                ),
              ),
              const SizedBox(height: 28),

              const Text(
                'Academic Access Restricted',
                style: AppTheme.heading2,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // SDD: displayRestrictionReason()
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.errorRed.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppTheme.errorRed.withOpacity(0.3)),
                ),
                child: Text(
                  restrictionReason.isNotEmpty
                      ? restrictionReason
                      : AppStrings.accessRestrictedMessage,
                  style: AppTheme.bodySecondary,
                  textAlign: TextAlign.center,
                ),
              ),

              if (outstandingAmount > 0) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundSecondary,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Outstanding Balance',
                          style: AppTheme.bodySecondary),
                      Text(
                        'RM ${outstandingAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppTheme.errorRed,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 36),

              // SDD: MapsToPaymentModule() — 'Pay Now' primary action
              ElevatedButton.icon(
                style: AppTheme.primaryButtonStyle,
                icon: const Icon(Icons.payment_outlined),
                label: const Text('Pay Now'),
                onPressed: () => context.go(
                  RouteNames.tuitionDashboard,
                  extra: {'userID': userID, 'fullName': ''},
                ),
              ),
              const SizedBox(height: 12),

              // SDD: MapsToLogin() — logout clears access block state
              OutlinedButton(
                style: AppTheme.secondaryButtonStyle,
                onPressed: () => context.go(RouteNames.login),
                child: const Text('Back to Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
