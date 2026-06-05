import '../core/middleware/firebase_service.dart';
import '../models/subject.dart';

// SubjectController [PKG-SAMS-008-003]
// Manages subject monitoring: viewing registered subjects, tracking
// academic progress, updating student subject records, and access validation.
class SubjectController {
  final FirebaseService _firebaseService = FirebaseService();

  // SDD: retrieveAcademicSubjects() — Retrieves registered subjects for student
  Future<List<Subject>> getStudentSubjects(int studentID) async {
    try {
      final regSnapshot = await _firebaseService.queryWhere(
          'registrations', 'userID', studentID);
      final subjectIDs = regSnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return data['subjectID'] as int;
      }).toList();

      final subjects = <Subject>[];
      for (final id in subjectIDs) {
        final doc =
            await _firebaseService.getDocument('subjects', id.toString());
        if (doc != null) {
          subjects.add(Subject.fromMap(doc.data() as Map<String, dynamic>));
        }
      }
      return subjects;
    } catch (e) {
      rethrow;
    }
  }

  // SDD: saveSubjectRecord() — Saves corrected subject record to database
  // Used by EditSubjectRecordPage. Only Faculty/Pusat Adab may call this.
  Future<bool> updateSubjectRecord(Subject subject) async {
    try {
      await _firebaseService.setDocument(
        'subjects',
        subject.subjectID.toString(),
        subject.toMap(),
      );
      return true;
    } catch (e) {
      rethrow;
    }
  }

  // SDD: searchStudentRecord() — Searches subject records by student ID
  Future<List<Subject>> searchByStudentID(int studentID) async {
    return await getStudentSubjects(studentID);
  }

  // SDD: retrieveCurriculumProgress() — Gets curriculum credit summary
  Future<Map<String, int>> getCurriculumProgress(int studentID) async {
    try {
      final snapshot = await _firebaseService.queryWhere(
          'curriculum_enrollments', 'studentID', studentID);
      int completed = 0;
      const int required = 8; // Default required credits — update from Firebase config
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data['claimStatus'] == 'Approved') {
          completed += (data['creditHour'] as int? ?? 0);
        }
      }
      return {'completed': completed, 'required': required};
    } catch (e) {
      rethrow;
    }
  }
}
