import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/bottom_navigation_bar.dart';
import '../../routes/route_names.dart';

// LecturerDashboardPage [PKG-SAMS-001-010]
// SDD Algorithm:
// 1. DisplayDashboard() — render academic schedule and quick-links
// 2. MapsToAttendanceModule() — routes to attendance code generation
// 3. MapsToSubjectMonitoring() — routes to student record overview
class LecturerDashboardPage extends StatelessWidget {
  final int userID;
  final String fullName;

  const LecturerDashboardPage({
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
        title: const Text('Lecturer Dashboard'),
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
              fullName.isNotEmpty ? fullName : 'Lecturer',
              style: AppTheme.heading1,
            ),
            const SizedBox(height: 28),

            const Text('Quick Actions', style: AppTheme.heading3),
            const SizedBox(height: 16),

            // SDD: MapsToAttendanceModule()
            _ActionTile(
              icon: Icons.qr_code_outlined,
              title: 'Generate Attendance Code',
              subtitle: 'Create a session code for your class',
              onTap: () => context.go(
                RouteNames.generateAttendanceCode,
                extra: {'userID': userID, 'fullName': fullName},
              ),
            ),
            const SizedBox(height: 12),

            // SDD: MapsToAttendanceModule() — session overview
            _ActionTile(
              icon: Icons.fact_check_outlined,
              title: 'Attendance Sessions',
              subtitle: 'View and manage attendance records',
              onTap: () => context.go(
                RouteNames.attendanceSession,
                extra: {'userID': userID, 'fullName': fullName},
              ),
            ),
            const SizedBox(height: 12),

            // SDD: MapsToSubjectMonitoring()
            _ActionTile(
              icon: Icons.monitor_heart_outlined,
              title: 'Subject Monitoring',
              subtitle: 'View student academic records',
              onTap: () => context.go(
                RouteNames.subjectMonitoring,
                extra: {'userID': userID, 'fullName': fullName},
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SAMSBottomNavigationBar(
        userRole: AppConstants.roleLecturer,
        currentIndex: 0,
        userID: userID,
        fullName: fullName,
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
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
