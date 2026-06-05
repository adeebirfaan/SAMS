import '../core/middleware/firebase_service.dart';
import '../core/middleware/gps_location_service.dart';
import '../models/attendance.dart';

// AttendanceController [PKG-SAMS-008-006 / PKG-SAMS-006-009]
// Manages attendance: generating codes, validating codes, verifying GPS
// location, recording attendance, and retrieving records.
class AttendanceController {
  final FirebaseService _firebaseService = FirebaseService();
  final GPSLocationService _gpsService = GPSLocationService();

  // SDD: generateAttendanceCode() — Generates unique attendance code for lecturer
  // Code format: 'XXX XXX' (6-digit displayed as two groups)
  Future<String> generateAttendanceCode({
    required int lecturerID,
    required int subjectID,
    required int expiryMinutes,
  }) async {
    try {
      final code = Attendance.generateAttendanceCode();
      final expiryTime =
          DateTime.now().add(Duration(minutes: expiryMinutes));

      await _firebaseService.setDocument(
        'attendance_codes',
        '${subjectID}_$lecturerID',
        {
          'code': code,
          'lecturerID': lecturerID,
          'subjectID': subjectID,
          'expiryTime': expiryTime.toIso8601String(),
          'generatedAt': DateTime.now().toIso8601String(),
        },
      );
      return code;
    } catch (e) {
      rethrow;
    }
  }

  // SDD: validateAttendanceCode() — Checks whether the code is valid and not expired
  Future<bool> validateAttendanceCode({
    required String enteredCode,
    required int subjectID,
  }) async {
    try {
      final docs = await _firebaseService.queryWhere(
          'attendance_codes', 'subjectID', subjectID);
      if (docs.docs.isEmpty) return false;

      final data = docs.docs.first.data() as Map<String, dynamic>;
      final storedCode = data['code'] as String;
      final expiryTime = DateTime.parse(data['expiryTime'] as String);

      if (storedCode != enteredCode) return false;
      if (DateTime.now().isAfter(expiryTime)) return false;
      return true;
    } catch (e) {
      return false;
    }
  }

  // SDD: verifyStudentLocation() — Validates GPS using GPSLocationService
  Future<bool> verifyStudentLocation() async {
    return await _gpsService.verifyLocation();
  }

  // SDD: recordAttendance() — Saves attendance record into the database
  Future<bool> recordAttendance({
    required int studentID,
    required int subjectID,
    required int lecturerID,
    required String attendanceCode,
  }) async {
    try {
      final locationString = await _gpsService.getLocationString();

      final attendance = Attendance(
        attendanceID: DateTime.now().millisecondsSinceEpoch,
        studentID: studentID,
        subjectID: subjectID,
        lecturerID: lecturerID,
        attendanceCode: attendanceCode,
        attendanceDateTime: DateTime.now(),
        gpsLocation: locationString ?? 'unknown',
        attendanceStatus: 'Present',
      );

      await _firebaseService.setDocument(
        'attendance',
        attendance.attendanceID.toString(),
        attendance.toMap(),
      );
      return true;
    } catch (e) {
      rethrow;
    }
  }

  // SDD: displayAttendanceRecord() — Retrieves attendance history for student/lecturer
  Future<List<Attendance>> getAttendanceRecords(int userID) async {
    try {
      final snapshot = await _firebaseService.queryWhere(
          'attendance', 'studentID', userID);
      return snapshot.docs.map((doc) {
        return Attendance.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  // SDD: displayAttendanceSummary() — Gets attendance summary grouped by subject
  Future<Map<int, int>> getAttendanceSummary(int studentID) async {
    try {
      final records = await getAttendanceRecords(studentID);
      final summary = <int, int>{};
      for (final record in records) {
        if (record.attendanceStatus == 'Present') {
          summary[record.subjectID] =
              (summary[record.subjectID] ?? 0) + 1;
        }
      }
      return summary;
    } catch (e) {
      rethrow;
    }
  }
}
