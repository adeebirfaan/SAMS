import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/bottom_navigation_bar.dart';
import '../../routes/route_names.dart';

// StudentDashboardPage [PKG-SAMS-001-013]
// SDD Algorithm:
// 1. DisplayDashboard() — render welcome header and module quick-links
// 2. MapsToAcademicAccessCheck() — every module tap triggers access gate
// 3. DisplayNotificationWidget() — show payment alert if unpaid
class StudentDashboardPage extends StatelessWidget {
  final int userID;
  final String fullName;

  const StudentDashboardPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  // SDD: MapsToAcademicAccessCheck() — routes through the access gate
  // before entering any academic module
  void _navigateWithAccessCheck(
      BuildContext context, String targetRoute) {
    context.go(RouteNames.academicAccessCheck, extra: {
      'userID': userID,
      'targetRoute': targetRoute,
    });
  }

  @override
  Widget build(BuildContext context) {
    // SDD: DisplayDashboard()
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Student Dashboard'),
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
            // Welcome header
            const Text(
              'Welcome back,',
              style: AppTheme.bodySecondary,
            ),
            Text(
              fullName.isNotEmpty ? fullName : 'Student',
              style: AppTheme.heading1,
            ),
            const SizedBox(height: 8),
            const Text(
              'UMPSA Student Academic Management System',
              style: AppTheme.caption,
            ),
            const SizedBox(height: 28),

            // Module grid
            const Text('Academic Modules', style: AppTheme.heading3),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
              children: [
                // SDD: MapsToAcademicAccessCheck() for each module
                _ModuleCard(
                  icon: Icons.app_registration_outlined,
                  label: 'Open\nRegistration',
                  onTap: () => _navigateWithAccessCheck(
                      context, RouteNames.openRegistration),
                ),
                _ModuleCard(
                  icon: Icons.monitor_heart_outlined,
                  label: 'Academic\nSubjects',
                  onTap: () => _navigateWithAccessCheck(
                      context, RouteNames.academicProgress),
                ),
                _ModuleCard(
                  icon: Icons.event_available_outlined,
                  label: 'Curriculum\nActivities',
                  onTap: () => _navigateWithAccessCheck(
                      context, RouteNames.curriculumActivityList),
                ),
                _ModuleCard(
                  icon: Icons.fact_check_outlined,
                  label: 'Attendance',
                  onTap: () => _navigateWithAccessCheck(
                      context, RouteNames.attendanceCheckIn),
                ),
                _ModuleCard(
                  icon: Icons.payment_outlined,
                  label: 'Tuition\nFees',
                  onTap: () => context.go(
                    RouteNames.tuitionDashboard,
                    extra: {'userID': userID, 'fullName': fullName},
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: SAMSBottomNavigationBar(
        userRole: AppConstants.roleStudent,
        currentIndex: 0,
        userID: userID,
        fullName: fullName,
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ModuleCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppTheme.accentTeal, size: 32),
              const SizedBox(height: 10),
              Text(
                label,
                style: AppTheme.bodyPrimary.copyWith(fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
