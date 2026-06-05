import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/user_access_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

// SplashPage [PKG-SAMS-001-001]
// SDD Algorithm:
// 1. DisplaySplash() — show university branding
// 2. checkActiveSession() — check for persisted UserID
// 3. IF valid: fetchUserRole() → MapsToDashboard()
// 4. ELSE: MapsToLogin()
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  final _controller = UserAccessController();
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    // SDD: DisplaySplash() — fade-in animation
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );
    _animController.forward();
    _initSession();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // SDD: checkActiveSession() + fetchUserRole() + MapsToDashboard() / MapsToLogin()
  Future<void> _initSession() async {
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    // SDD: checkActiveSession()
    if (!_controller.hasActiveSession()) {
      context.go(RouteNames.login);
      return;
    }

    try {
      final firebaseUser = _controller.getCurrentFirebaseUser();
      if (firebaseUser == null) {
        if (mounted) context.go(RouteNames.login);
        return;
      }

      // SDD: fetchUserRole()
      final uid = int.tryParse(firebaseUser.uid) ?? 0;
      final user = await _controller.getUserProfile(uid);
      if (user == null) {
        if (mounted) context.go(RouteNames.login);
        return;
      }

      // SDD: MapsToDashboard()
      final route = _controller.getDashboardRoute(user.role);
      if (mounted) {
        context.go(route, extra: {
          'userID': user.userID,
          'fullName': user.fullName,
        });
      }
    } catch (_) {
      if (mounted) context.go(RouteNames.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    // SDD: DisplaySplash() — university branding screen
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.backgroundSecondary,
                  shape: BoxShape.circle,
                  border:
                      Border.all(color: AppTheme.accentTeal, width: 2),
                ),
                child: const Icon(
                  Icons.school_outlined,
                  size: 52,
                  color: AppTheme.accentTeal,
                ),
              ),
              const SizedBox(height: 28),
              const Text('SAMS', style: AppTheme.heading1),
              const SizedBox(height: 8),
              const Text(
                'UMPSA Student Academic\nManagement System',
                style: AppTheme.bodySecondary,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 60),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.accentTeal),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
