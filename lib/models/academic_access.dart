import 'package:cloud_firestore/cloud_firestore.dart';

// AcademicAccess [PKG-SAMS-009-002]
// Stores academic access eligibility data including tuition fee clearance,
// academic week validation, and access restriction information.
class AcademicAccess {
  final int academicAccessID;
  final int userID;
  final int currentAcademicWeek;
  final String paymentStatus;
  final String accessStatus;
  final String? restrictionReason;
  final DateTime checkedDate;

  const AcademicAccess({
    required this.academicAccessID,
    required this.userID,
    required this.currentAcademicWeek,
    required this.paymentStatus,
    required this.accessStatus,
    this.restrictionReason,
    required this.checkedDate,
  });

  // SDD: toMap()
  Map<String, dynamic> toMap() => {
    'academicAccessID': academicAccessID,
    'userID': userID,
    'currentAcademicWeek': currentAcademicWeek,
    'paymentStatus': paymentStatus,
    'accessStatus': accessStatus,
    'restrictionReason': restrictionReason,
    'checkedDate': Timestamp.fromDate(checkedDate),
  };

  // SDD: fromMap()
  factory AcademicAccess.fromMap(Map<String, dynamic> map) => AcademicAccess(
    academicAccessID: map['academicAccessID'] as int,
    userID: map['userID'] as int,
    currentAcademicWeek: map['currentAcademicWeek'] as int,
    paymentStatus: map['paymentStatus'] as String,
    accessStatus: map['accessStatus'] as String,
    restrictionReason: map['restrictionReason'] as String?,
    checkedDate: (map['checkedDate'] as Timestamp).toDate(),
  );

  factory AcademicAccess.fromFirestore(DocumentSnapshot doc) =>
      AcademicAccess.fromMap(doc.data() as Map<String, dynamic>);
}
