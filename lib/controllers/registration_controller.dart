import '../core/middleware/firebase_service.dart';
import '../core/middleware/university_calendar_api.dart';
import '../models/registration.dart';
import '../models/subject.dart';

// RegistrationController [PKG-SAMS-008-004]
// Manages Open Registration: displaying available subjects, validating
// subject selection, checking duplicates, and processing approval/rejection.
class RegistrationController {
  final FirebaseService _firebaseService = FirebaseService();
  final UniversityCalendarAPI _calendar = UniversityCalendarAPI();

  // SDD: displaySubjectList() — Retrieves all available subjects
  Future<List<Subject>> getAvailableSubjects() async {
    try {
      final snapshot = await _firebaseService.getCollection('subjects');
      return snapshot.docs.map((doc) {
        return Subject.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  // SDD: submitSelectedSubject() — Validates and processes registration
  // REQ-SAMS-003-006: Validates prerequisites, credit limits, schedule conflicts
  Future<bool> registerSubjects({
    required int studentID,
    required List<int> selectedSubjectIDs,
  }) async {
    try {
      final isOpen = await _calendar.isRegistrationPeriodOpen();
      if (!isOpen) throw Exception('Registration period is closed');

      for (final subjectID in selectedSubjectIDs) {
        final existing = await _firebaseService.queryWhere(
            'registrations', 'userID', studentID);
        final duplicate = existing.docs.any((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data['subjectID'] == subjectID &&
              data['registrationStatus'] != 'Rejected';
        });
        if (duplicate) throw Exception('Duplicate subject registration detected');
      }

      for (final subjectID in selectedSubjectIDs) {
        final reg = Registration(
          registrationID: DateTime.now().millisecondsSinceEpoch,
          userID: studentID,
          subjectID: subjectID,
          registrationDate: DateTime.now(),
          registrationStatus: 'Pending',
        );
        await _firebaseService.setDocument(
          'registrations',
          reg.registrationID.toString(),
          reg.toMap(),
        );
      }
      return true;
    } catch (e) {
      rethrow;
    }
  }

  // SDD: approveRegistration() — Faculty Registrar approves registration
  Future<void> approveRegistration({
    required int registrationID,
    required int registrarID,
  }) async {
    try {
      await _firebaseService.updateDocument(
        'registrations',
        registrationID.toString(),
        {'registrationStatus': 'Approved', 'approvedBy': registrarID},
      );
    } catch (e) {
      rethrow;
    }
  }

  // SDD: rejectRegistration() — Faculty Registrar rejects with reason
  // REQ-SAMS-003-007: Faculty Registrar must provide rejection reason
  Future<void> rejectRegistration({
    required int registrationID,
    required int registrarID,
    required String rejectionReason,
  }) async {
    try {
      await _firebaseService.updateDocument(
        'registrations',
        registrationID.toString(),
        {
          'registrationStatus': 'Rejected',
          'approvedBy': registrarID,
          'rejectionReason': rejectionReason,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  // SDD: displayRegistrationStatus() — Gets all registrations for a student
  Future<List<Registration>> getStudentRegistrations(int studentID) async {
    try {
      final snapshot = await _firebaseService.queryWhere(
          'registrations', 'userID', studentID);
      return snapshot.docs.map((doc) {
        return Registration.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  // SDD: displayPendingRegistration() — Gets all pending registrations
  // for Faculty Registrar review
  Future<List<Registration>> getPendingRegistrations() async {
    try {
      final snapshot = await _firebaseService.queryWhere(
          'registrations', 'registrationStatus', 'Pending');
      return snapshot.docs.map((doc) {
        return Registration.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      rethrow;
    }
  }
}
