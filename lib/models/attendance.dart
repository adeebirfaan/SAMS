import 'package:cloud_firestore/cloud_firestore.dart';

// Attendance [PKG-SAMS-009-005 / PKG-SAMS-006-010]
// Stores attendance-related data including session details, attendance codes,
// GPS validation records, and attendance status.
class Attendance {
  final int attendanceID;
  final int studentID;
  final int subjectID;
  final int lecturerID;
  final String attendanceCode;
  final DateTime attendanceDateTime;
  final String gpsLocation;
  final String attendanceStatus; // Present, Failed

  const Attendance({
    required this.attendanceID,
    required this.studentID,
    required this.subjectID,
    required this.lecturerID,
    required this.attendanceCode,
    required this.attendanceDateTime,
    required this.gpsLocation,
    required this.attendanceStatus,
  });

  // SDD: generateAttendanceCode() — Generates unique attendance code value
  static String generateAttendanceCode() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final code = (timestamp % 900000 + 100000).toString();
    return '${code.substring(0, 3)} ${code.substring(3)}';
  }

  // SDD: validateAttendanceStatus() — Validates attendance record status
  bool validateAttendanceStatus() {
    return attendanceStatus == 'Present' || attendanceStatus == 'Failed';
  }

  // SDD: updateAttendanceRecord() — Returns a copy with updated status
  Attendance updateAttendanceRecord({required String newStatus}) {
    return Attendance(
      attendanceID: attendanceID,
      studentID: studentID,
      subjectID: subjectID,
      lecturerID: lecturerID,
      attendanceCode: attendanceCode,
      attendanceDateTime: attendanceDateTime,
      gpsLocation: gpsLocation,
      attendanceStatus: newStatus,
    );
  }

  // SDD: toMap()
  Map<String, dynamic> toMap() => {
    'attendanceID': attendanceID,
    'studentID': studentID,
    'subjectID': subjectID,
    'lecturerID': lecturerID,
    'attendanceCode': attendanceCode,
    'attendanceDateTime': Timestamp.fromDate(attendanceDateTime),
    'gpsLocation': gpsLocation,
    'attendanceStatus': attendanceStatus,
  };

  // SDD: fromMap()
  factory Attendance.fromMap(Map<String, dynamic> map) => Attendance(
    attendanceID: map['attendanceID'] as int,
    studentID: map['studentID'] as int,
    subjectID: map['subjectID'] as int,
    lecturerID: map['lecturerID'] as int,
    attendanceCode: map['attendanceCode'] as String,
    attendanceDateTime: (map['attendanceDateTime'] as Timestamp).toDate(),
    gpsLocation: map['gpsLocation'] as String,
    attendanceStatus: map['attendanceStatus'] as String,
  );

  factory Attendance.fromFirestore(DocumentSnapshot doc) =>
      Attendance.fromMap(doc.data() as Map<String, dynamic>);
}
