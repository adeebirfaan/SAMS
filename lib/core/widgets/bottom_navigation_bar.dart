import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_theme.dart';
import '../constants/app_constants.dart';
import '../../routes/route_names.dart';

// SAMSBottomNavigationBar [PKG-SAMS-001-007]
// SDD: DisplayNavigationBar() + checkUserRole() + onTabTapped()
// Persistent navigation component that filters tabs based on user role.
class SAMSBottomNavigationBar extends StatelessWidget {
  final String userRole;
  final int currentIndex;
  final int userID;
  final String fullName;

  const SAMSBottomNavigationBar({
    super.key,
    required this.userRole,
    required this.currentIndex,
    required this.userID,
    required this.fullName,
  });

  // SDD: checkUserRole() — Returns navigation items filtered by role
  List<_NavItem> _getItemsForRole(String role) {
    switch (role) {
      case AppConstants.roleStudent:
        return [
          _NavItem(Icons.dashboard_outlined, 'Dashboard',
              RouteNames.studentDashboard),
          _NavItem(Icons.app_registration_outlined, 'Register',
              RouteNames.openRegistration),
          _NavItem(Icons.monitor_heart_outlined, 'Monitoring',
              RouteNames.academicProgress),
        ];
      case AppConstants.roleLecturer:
        return [
          _NavItem(Icons.dashboard_outlined, 'Dashboard',
              RouteNames.lecturerDashboard),
          _NavItem(Icons.fact_check_outlined, 'Attendance',
              RouteNames.attendanceSession),
          _NavItem(Icons.person_outlined, 'Profile', RouteNames.profile),
        ];
      case AppConstants.roleFacultyRegistrar:
        return [
          _NavItem(Icons.dashboard_outlined, 'Dashboard',
              RouteNames.facultyRegistrarDashboard),
          _NavItem(Icons.app_registration_outlined, 'Registrations',
              RouteNames.pendingRegistration),
          _NavItem(Icons.monitor_heart_outlined, 'Monitoring',
              RouteNames.subjectMonitoring),
        ];
      case AppConstants.roleTreasury:
        return [
          _NavItem(Icons.dashboard_outlined, 'Dashboard',
              RouteNames.treasuryDashboard),
          _NavItem(Icons.payment_outlined, 'Tuition',
              RouteNames.tuitionDashboard),
          _NavItem(Icons.notifications_outlined, 'Notify',
              RouteNames.paymentNotification),
        ];
      case AppConstants.rolePusatAdab:
        return [
          _NavItem(Icons.dashboard_outlined, 'Dashboard',
              RouteNames.pusatAdabDashboard),
          _NavItem(Icons.verified_outlined, 'Claims',
              RouteNames.pusatAdabClaimReview),
          _NavItem(Icons.person_outlined, 'Profile', RouteNames.profile),
        ];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    // SDD: DisplayNavigationBar()
    final items = _getItemsForRole(userRole);
    if (items.isEmpty) return const SizedBox.shrink();

    return BottomNavigationBar(
      backgroundColor: AppTheme.backgroundSecondary,
      selectedItemColor: AppTheme.accentTeal,
      unselectedItemColor: AppTheme.textHint,
      currentIndex: currentIndex.clamp(0, items.length - 1),
      type: BottomNavigationBarType.fixed,
      // SDD: onTabTapped()
      onTap: (index) {
        context.go(
          items[index].route,
          extra: {'userID': userID, 'fullName': fullName},
        );
      },
      items: items
          .map((item) => BottomNavigationBarItem(
                icon: Icon(item.icon),
                label: item.label,
              ))
          .toList(),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String route;
  _NavItem(this.icon, this.label, this.route);
}
