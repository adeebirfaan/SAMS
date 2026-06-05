import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/academic_access_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../routes/route_names.dart';

// AcademicAccessCheckPage [PKG-SAMS-002-001]
// SDD Algorithm:
// 1. DisplayCheckScreen() — show loading indicator while checking
// 2. retrieveAccessData() — query CurrentAcademicWeek + PaymentStatus
// 3. verifyEligibility() — evaluate Week 5 block rule
// 4. IF Allowed: routeUser() → targetRoute
// 5. IF Blocked: MapsToAccessRestricted()
// E1: DB connection failure → MapsToServerTimeoutError()
class AcademicAccessCheckPage extends StatefulWidget {
  final int userID;
  final String targetRoute;

  const AcademicAccessCheckPage({
    super.key,
    required this.userID,
    required this.targetRoute,
  });

  @override
  State<AcademicAccessCheckPage> createState() =>
      _AcademicAccessCheckPageState();
}

class _AcademicAccessCheckPageState
    extends State<AcademicAccessCheckPage> {
  final _controller = AcademicAccessController();

  @override
  void initState() {
    super.initState();
    // SDD: retrieveAccessData() + verifyEligibility() + routeUser()
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    try {
      // SDD: retrieveAccessData() — fetches week + payment status
      // SDD: verifyEligibility() — evaluates Week 5 block rule
      // SDD: updateAccessStatus() — records result to Firestore
      final accessStatus =
          await _controller.checkAndRouteAccess(widget.userID);

      if (!mounted) return;

      if (accessStatus == 'Allowed') {
        // SDD: routeUser() → targetRoute
        context.go(widget.targetRoute);
      } else {
        // SDD: MapsToAccessRestricted()
        if (!mounted) return;
        context.go(RouteNames.accessRestricted, extra: {
          'userID': widget.userID,
          'outstandingAmount': 0.0,
          'restrictionReason': AppStrings.accessRestrictedMessage,
        });
      }
    } catch (_) {
      // SDD E1: DB connection failure → MapsToServerTimeoutError()
      if (mounted) context.go(RouteNames.serverTimeoutError);
    }
  }

  @override
  Widget build(BuildContext context) {
    // SDD: DisplayCheckScreen() — loading state while check runs
    return const Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.accentTeal),
              ),
            ),
            SizedBox(height: 24),
            Text('Verifying Academic Access',
                style: AppTheme.heading3),
            SizedBox(height: 8),
            Text(
              'Checking tuition fee clearance\nand academic week status…',
              style: AppTheme.bodySecondary,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
