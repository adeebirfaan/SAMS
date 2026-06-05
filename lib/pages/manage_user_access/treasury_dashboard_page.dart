import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/bottom_navigation_bar.dart';
import '../../routes/route_names.dart';

// TreasuryDashboardPage [PKG-SAMS-001-003]
// SDD Algorithm:
// 1. DisplayDashboard() — render financial summaries and quick-links
// 2. MapsToTuitionModule() — routes to tuition fee management
// 3. MapsToNotifications() — routes to payment notification tools
class TreasuryDashboardPage extends StatelessWidget {
  final int userID;
  final String fullName;

  const TreasuryDashboardPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  Widget build(BuildContext context) {
    // SDD: DisplayDashboard()
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Treasury Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () =>
                context.go(RouteNames.profile, extra: userID),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Welcome,', style: AppTheme.bodySecondary),
            Text(
              fullName.isNotEmpty ? fullName : 'Treasury',
              style: AppTheme.heading1,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.accentBlue.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: AppTheme.accentBlue.withOpacity(0.4)),
              ),
              child: const Text('Treasury',
                  style: TextStyle(
                      color: AppTheme.accentTeal, fontSize: 12)),
            ),
            const SizedBox(height: 28),

            const Text('Financial Tools', style: AppTheme.heading3),
            const SizedBox(height: 16),

            // SDD: MapsToTuitionModule()
            _TreasuryTile(
              icon: Icons.payment_outlined,
              title: 'Tuition Fee Management',
              subtitle: 'View and manage student tuition fee records',
              onTap: () => context.go(
                RouteNames.tuitionDashboard,
                extra: {'userID': userID, 'fullName': fullName},
              ),
            ),
            const SizedBox(height: 12),

            // SDD: MapsToNotifications()
            _TreasuryTile(
              icon: Icons.notifications_active_outlined,
              title: 'Payment Notifications',
              subtitle: 'Send fee reminders to students with outstanding balance',
              onTap: () => context.go(
                RouteNames.paymentNotification,
                extra: {'userID': userID, 'fullName': fullName},
              ),
            ),
            const SizedBox(height: 12),

            _TreasuryTile(
              icon: Icons.history_outlined,
              title: 'Payment History',
              subtitle: 'View all completed tuition fee transactions',
              onTap: () => context.go(
                RouteNames.paymentHistory,
                extra: {'userID': userID, 'fullName': fullName},
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SAMSBottomNavigationBar(
        userRole: AppConstants.roleTreasury,
        currentIndex: 0,
        userID: userID,
        fullName: fullName,
      ),
    );
  }
}

class _TreasuryTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _TreasuryTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppTheme.accentTeal, size: 28),
        title: Text(title, style: AppTheme.heading3),
        subtitle: Text(subtitle, style: AppTheme.caption),
        trailing: const Icon(Icons.chevron_right,
            color: AppTheme.textHint),
        onTap: onTap,
      ),
    );
  }
}
