import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../core/middleware/firebase_service.dart';
import '../core/constants/app_constants.dart';
import '../models/user.dart';

// UserAccessController [PKG-SAMS-008-001]
// Manages user access: registration, login, logout, profile update,
// session handling, and role-based dashboard navigation.
class UserAccessController {
  final FirebaseService _firebaseService = FirebaseService();

  // SDD: submitLogin() — Sends credentials to Firebase Auth
  // Used by LoginPage. Returns the User model on success.
  Future<User?> login(String email, String password) async {
    try {
      final credential = await _firebaseService.signIn(email, password);
      if (credential?.user == null) return null;
      final uid = int.tryParse(credential!.user!.uid) ?? 0;
      return await _firebaseService.getUser(uid);
    } catch (e) {
      rethrow;
    }
  }

  // SDD: submitRegistration() — Validates and saves new account to database
  // Used by RegisterPage. REQ-SAMS-001-001.
  Future<bool> register({
    required String fullName,
    required String umpsaID,
    required String email,
    required String password,
    required String role,
    String? phoneNumber,
  }) async {
    try {
      final credential = await _firebaseService.signUp(email, password);
      if (credential?.user == null) return false;

      final user = User(
        userID: DateTime.now().millisecondsSinceEpoch,
        fullName: fullName,
        umpsaID: umpsaID,
        email: email,
        password: password,
        role: role,
        phoneNumber: phoneNumber,
        profileStatus: 'Active',
      );
      await _firebaseService.saveUser(user);
      return true;
    } catch (e) {
      rethrow;
    }
  }

  // SDD: requestLogout() — Ends secure session, redirects to landing page
  Future<void> logout() async {
    await _firebaseService.signOut();
  }

  // SDD: fetchUserDetails() — Retrieves full user record using active UserID
  Future<User?> getUserProfile(int userID) async {
    return await _firebaseService.getUser(userID);
  }

  // SDD: saveProfileChanges() — Submits updated attributes to database
  // Used by ProfilePage. REQ-SAMS-001-005.
  Future<bool> updateProfile(User updatedUser) async {
    try {
      await _firebaseService.saveUser(updatedUser);
      return true;
    } catch (e) {
      rethrow;
    }
  }

  // SDD: routeByRole() — Reads Role to determine dashboard destination
  // Returns a route name string from RouteNames constants
  String getDashboardRoute(String role) {
    switch (role) {
      case AppConstants.roleStudent:
        return '/student-dashboard';
      case AppConstants.roleLecturer:
        return '/lecturer-dashboard';
      case AppConstants.roleFacultyRegistrar:
        return '/registrar-dashboard';
      case AppConstants.roleTreasury:
        return '/treasury-dashboard';
      case AppConstants.rolePusatAdab:
        return '/pusat-adab-dashboard';
      default:
        return '/login';
    }
  }

  // SDD: checkActiveSession() — Checks device for a persisted UserID
  bool hasActiveSession() {
    return _firebaseService.currentUser != null;
  }

  // SDD: checkActiveSession() support — returns Firebase User object
  // Used by SplashPage to retrieve uid for role-based routing
  fb.User? getCurrentFirebaseUser() {
    return _firebaseService.currentUser;
  }

  // SDD: fetchUserRole() — Retrieves Role for role-based routing
  Future<String?> getUserRole(int userID) async {
    return await _firebaseService.getUserRole(userID);
  }
}
