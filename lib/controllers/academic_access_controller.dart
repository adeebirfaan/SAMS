import '../core/middleware/firebase_service.dart';
import '../core/middleware/university_calendar_api.dart';
import '../core/constants/app_constants.dart';
import '../models/academic_access.dart';

// AcademicAccessController [PKG-SAMS-008-002]
// Verifies student academic access eligibility by checking tuition fee
// status, academic week, and access restriction rules (Week 5 block).
class AcademicAccessController {
  final FirebaseService _firebaseService = FirebaseService();
  final UniversityCalendarAPI _calendar = UniversityCalendarAPI();

  // SDD: retrieveAccessData() — Queries database for CurrentAcademicWeek
  // and PaymentStatus for the given UserID
  Future<Map<String, dynamic>> retrieveAccessData(int userID) async {
    try {
      final week = await _calendar.getCurrentAcademicWeek();
      final tuitionDoc = await _firebaseService.getDocument(
          'tuition_fees', userID.toString());

      String paymentStatus = 'Unpaid';
      if (tuitionDoc != null && tuitionDoc.exists) {
        final data = tuitionDoc.data() as Map<String, dynamic>;
        paymentStatus = data['paymentStatus'] as String? ?? 'Unpaid';
      }

      return {
        'currentAcademicWeek': week,
        'paymentStatus': paymentStatus,
      };
    } catch (e) {
      rethrow;
    }
  }

  // SDD: verifyEligibility() — Evaluates Week 5 tuition block policy
  // Returns true (Allowed) if: week < 5 OR payment is 'Paid'
  // Returns false (Blocked) if: week >= 5 AND payment is NOT 'Paid'
  bool verifyEligibility({
    required int currentAcademicWeek,
    required String paymentStatus,
  }) {
    if (currentAcademicWeek < AppConstants.academicWeekBlockThreshold) {
      return true;
    }
    return paymentStatus == 'Paid';
  }

  // SDD: updateAccessStatus() — Sets AccessStatus to Allowed or Blocked
  Future<void> updateAccessStatus({
    required int userID,
    required String accessStatus,
    required int currentAcademicWeek,
    required String paymentStatus,
    String? restrictionReason,
  }) async {
    try {
      final record = AcademicAccess(
        academicAccessID: DateTime.now().millisecondsSinceEpoch,
        userID: userID,
        currentAcademicWeek: currentAcademicWeek,
        paymentStatus: paymentStatus,
        accessStatus: accessStatus,
        restrictionReason: restrictionReason,
        checkedDate: DateTime.now(),
      );
      await _firebaseService.setDocument(
        'academic_access',
        userID.toString(),
        record.toMap(),
      );
    } catch (e) {
      rethrow;
    }
  }

  // SDD: routeUser() — Full access check flow used by AcademicAccessCheckPage
  // Returns 'Allowed' or 'Blocked'. Throws on DB connection failure (E1).
  Future<String> checkAndRouteAccess(int userID) async {
    final data = await retrieveAccessData(userID);
    final week = data['currentAcademicWeek'] as int;
    final paymentStatus = data['paymentStatus'] as String;

    final allowed = verifyEligibility(
      currentAcademicWeek: week,
      paymentStatus: paymentStatus,
    );

    final accessStatus = allowed ? 'Allowed' : 'Blocked';
    final reason = allowed
        ? null
        : 'Unpaid tuition fees. Academic week: $week';

    await updateAccessStatus(
      userID: userID,
      accessStatus: accessStatus,
      currentAcademicWeek: week,
      paymentStatus: paymentStatus,
      restrictionReason: reason,
    );

    return accessStatus;
  }
}
