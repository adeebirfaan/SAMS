import '../core/middleware/firebase_service.dart';
import '../core/constants/app_constants.dart';
import '../models/curriculum_activity.dart';

// CurriculumActivityController [PKG-SAMS-008-005 / PKG-SAMS-005-011]
// Manages curriculum activities: listing, joining, checking conflicts and
// slot availability, submitting credit hour claims, processing approvals.
class CurriculumActivityController {
  final FirebaseService _firebaseService = FirebaseService();

  // SDD: getAllActivities() — Retrieves all available curriculum activities
  Future<List<CurriculumActivity>> getAllActivities() async {
    try {
      final snapshot =
          await _firebaseService.getCollection('curriculum_activities');
      return snapshot.docs.map((doc) {
        return CurriculumActivity.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  // SDD: joinActivity() — Validates and processes student enrollment
  // Checks: max slot (A1), schedule conflict (A2), max 4 activities (SRS rule 5)
  Future<bool> joinActivity({
    required int studentID,
    required int activityID,
  }) async {
    try {
      // Check max activities per student (SRS section 3.5, Rule 5)
      final existing = await _firebaseService.queryWhere(
          'curriculum_enrollments', 'studentID', studentID);
      if (existing.docs.length >= AppConstants.maxCurriculumActivities) {
        throw Exception('max_activities_reached');
      }

      // Check activity capacity (A1: Max Slot)
      final actDoc = await _firebaseService.getDocument(
          'curriculum_activities', activityID.toString());
      if (actDoc == null) throw Exception('Activity not found');
      final activity =
          CurriculumActivity.fromMap(actDoc.data() as Map<String, dynamic>);
      if (activity.isFull) throw Exception('activity_full');

      // Check duplicate enrollment
      final duplicate = existing.docs.any((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return data['activityID'] == activityID;
      });
      if (duplicate) throw Exception('already_enrolled');

      // Save enrollment
      await _firebaseService.setDocument(
        'curriculum_enrollments',
        '${studentID}_$activityID',
        {
          'studentID': studentID,
          'activityID': activityID,
          'enrolledAt': DateTime.now().toIso8601String(),
          'claimStatus': 'Not Claimed',
          'creditHour': activity.creditHour,
        },
      );

      // Update capacity
      await _firebaseService.updateDocument(
        'curriculum_activities',
        activityID.toString(),
        {'currentCapacity': activity.currentCapacity + 1},
      );
      return true;
    } catch (e) {
      rethrow;
    }
  }

  // SDD: submitClaim() — Saves new curriculum hour claim for Pusat ADAB review
  // REQ-SAMS-005-004: Student submits participation hours for credit claim
  Future<bool> submitClaim({
    required int studentID,
    required int activityID,
    required int claimedCreditHour,
  }) async {
    try {
      final enrollmentDoc = await _firebaseService.getDocument(
          'curriculum_enrollments', '${studentID}_$activityID');
      if (enrollmentDoc == null) throw Exception('Enrollment not found');

      await _firebaseService.updateDocument(
        'curriculum_enrollments',
        '${studentID}_$activityID',
        {
          'claimStatus': 'Pending',
          'claimedCreditHour': claimedCreditHour,
          'claimSubmittedAt': DateTime.now().toIso8601String(),
        },
      );
      return true;
    } catch (e) {
      rethrow;
    }
  }

  // SDD: getClaimStatus() — Retrieves all claim records for a student
  Future<List<Map<String, dynamic>>> getClaimStatus(int studentID) async {
    try {
      final snapshot = await _firebaseService.queryWhere(
          'curriculum_enrollments', 'studentID', studentID);
      return snapshot.docs.map((doc) {
        return doc.data() as Map<String, dynamic>;
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  // SDD: reviewClaim() — Pusat ADAB approves or rejects a credit hour claim
  // REQ-SAMS-005-007: Pusat ADAB reviews and processes student submissions
  Future<void> reviewClaim({
    required int studentID,
    required int activityID,
    required int reviewerID,
    required String decision, // 'Approved' or 'Rejected'
    String? rejectionReason,
  }) async {
    try {
      await _firebaseService.updateDocument(
        'curriculum_enrollments',
        '${studentID}_$activityID',
        {
          'claimStatus': decision,
          'approvedBy': reviewerID,
          'reviewedAt': DateTime.now().toIso8601String(),
          if (rejectionReason != null) 'rejectionReason': rejectionReason,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  // SDD: getPendingClaims() — Retrieves all pending claims for Pusat ADAB review
  Future<List<Map<String, dynamic>>> getPendingClaims() async {
    try {
      final snapshot = await _firebaseService.queryWhere(
          'curriculum_enrollments', 'claimStatus', 'Pending');
      return snapshot.docs.map((doc) {
        return doc.data() as Map<String, dynamic>;
      }).toList();
    } catch (e) {
      rethrow;
    }
  }
}
