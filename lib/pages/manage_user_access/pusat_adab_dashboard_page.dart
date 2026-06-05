import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/bottom_navigation_bar.dart';
import '../../routes/route_names.dart';

// PusatAdabDashboardPage [PKG-SAMS-001-009]
// SDD Algorithm:
// 1. DisplayDashboard() — centralized view of pending curriculum claims
// 2. MapsToClaimReview() — routes to curriculum claim review tools
// 3. MapsToSubjectMonitoring() — routes to curriculum subject monitoring
class PusatAdabDashboardPage extends StatelessWidget {
  final int userID;
  final String fullName;

  const PusatAdabDashboardPage({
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
        title: const Text('Pusat ADAB Dashboard'),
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
              fullName.isNotEmpty ? fullName : 'Pusat ADAB',
              style: AppTheme.heading1,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.successGreen.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: AppTheme.successGreen.withOpacity(0.4)),
              ),
              child: const Text('Pusat ADAB',
                  style: TextStyle(
                      color: AppTheme.successGreen, fontSize: 12)),
            ),
            const SizedBox(height: 28),

            const Text('Curriculum Management', style: AppTheme.heading3),
            const SizedBox(height: 16),

            // SDD: MapsToClaimReview()
            _AdabTile(
              icon: Icons.verified_outlined,
              title: 'Curriculum Credit Claims',
              subtitle: 'Review and approve student credit hour submissions',
              onTap: () => context.go(
                RouteNames.pusatAdabClaimReview,
                extra: {'userID': userID, 'fullName': fullName},
              ),
            ),
            const SizedBox(height: 12),

            // SDD: MapsToSubjectMonitoring()
            _AdabTile(
              icon: Icons.monitor_heart_outlined,
              title: 'Subject Monitoring',
              subtitle: 'View and manage student curriculum subject records',
              onTap: () => context.go(
                RouteNames.subjectMonitoring,
                extra: {'userID': userID, 'fullName': fullName},
              ),
            ),
            const SizedBox(height: 12),

            _AdabTile(
              icon: Icons.event_available_outlined,
              title: 'Curriculum Activities',
              subtitle: 'Manage available curriculum activity listings',
              onTap: () => context.go(
                RouteNames.curriculumActivityList,
                extra: {'userID': userID, 'fullName': fullName},
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SAMSBottomNavigationBar(
        userRole: AppConstants.rolePusatAdab,
        currentIndex: 0,
        userID: userID,
        fullName: fullName,
      ),
    );
  }
}

class _AdabTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AdabTile({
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
