import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/app_constants.dart';

// UniversityCalendarAPI [PKG-SAMS-010-004]
// Provides academic calendar information: current academic week,
// registration periods, and academic access restriction validation.
class UniversityCalendarAPI {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // SDD: retrieveCurrentWeek() — Called by AcademicAccessController
  // Fetches current academic week from Firestore 'calendar' collection.
  // The document 'current_semester' must have a field 'currentWeek' (int).
  Future<int> getCurrentAcademicWeek() async {
    try {
      final doc =
          await _db.collection('calendar').doc('current_semester').get();
      if (doc.exists && doc.data() != null) {
        return doc.data()!['currentWeek'] as int;
      }
      return _calculateWeekFromSemesterStart();
    } catch (_) {
      return _calculateWeekFromSemesterStart();
    }
  }

  // Calculates the academic week based on a hardcoded semester start.
  // Replace semesterStartDate with the actual semester start from Firebase.
  int _calculateWeekFromSemesterStart() {
    final semesterStartDate = DateTime(2026, 1, 13); // Update each semester
    final now = DateTime.now();
    final daysDiff = now.difference(semesterStartDate).inDays;
    return (daysDiff / 7).floor() + 1;
  }

  // SDD: verifyEligibility() logic support —
  // Returns true if current week is BEFORE the block threshold (Week 5)
  Future<bool> isBeforeAccessBlock() async {
    final week = await getCurrentAcademicWeek();
    return week < AppConstants.academicWeekBlockThreshold;
  }

  // Returns true if registration period is currently open
  Future<bool> isRegistrationPeriodOpen() async {
    try {
      final doc =
          await _db.collection('calendar').doc('current_semester').get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        final registrationStart =
            (data['registrationStart'] as Timestamp).toDate();
        final registrationEnd =
            (data['registrationEnd'] as Timestamp).toDate();
        final now = DateTime.now();
        return now.isAfter(registrationStart) && now.isBefore(registrationEnd);
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
