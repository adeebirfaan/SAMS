import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/bottom_navigation_bar.dart';
import '../../routes/route_names.dart';

// FacultyRegistrarDashboardPage [PKG-SAMS-001-012]
// SDD Algorithm:
// 1. DisplayDashboard() — render registration period status and quick-links
// 2. MapsToPendingRegistration() — routes to pending student registrations
// 3. MapsToSubjectMonitoring() — routes to academic monitoring tools
class FacultyRegistrarDashboardPage extends StatelessWidget {
  final int userID;
  final String fullName;

  const FacultyRegistrarDashboardPage({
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
        title: const Text('Registrar Dashboard'),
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
              fullName.isNotEmpty ? fullName : 'Registrar',
              style: AppTheme.heading1,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.accentTeal.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: AppTheme.accentTeal.withOpacity(0.4)),
              ),
              child: const Text('Faculty Registrar',
                  style: TextStyle(
                      color: AppTheme.accentTeal, fontSize: 12)),
            ),
            const SizedBox(height: 28),

            const Text('Management Tools', style: AppTheme.heading3),
            const SizedBox(height: 16),

            // SDD: MapsToPendingRegistration()
            _DashTile(
              icon: Icons.pending_actions_outlined,
              title: 'Pending Registrations',
              subtitle: 'Review and approve student subject registrations',
              onTap: () => context.go(
                RouteNames.pendingRegistration,
                extra: {'userID': userID, 'fullName': fullName},
              ),
            ),
            const SizedBox(height: 12),

            // SDD: MapsToSubjectMonitoring()
            _DashTile(
              icon: Icons.monitor_heart_outlined,
              title: 'Subject Monitoring',
              subtitle: 'Search and review student subject records',
              onTap: () => context.go(
                RouteNames.subjectMonitoring,
                extra: {'userID': userID, 'fullName': fullName},
              ),
            ),
            const SizedBox(height: 12),

            _DashTile(
              icon: Icons.notifications_active_outlined,
              title: 'Payment Notifications',
              subtitle: 'Send reminders to students with outstanding fees',
              onTap: () => context.go(
                RouteNames.paymentNotification,
                extra: {'userID': userID, 'fullName': fullName},
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SAMSBottomNavigationBar(
        userRole: AppConstants.roleFacultyRegistrar,
        currentIndex: 0,
        userID: userID,
        fullName: fullName,
      ),
    );
  }
}

class _DashTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DashTile({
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
