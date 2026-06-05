import 'package:cloud_firestore/cloud_firestore.dart';

// Registration [PKG-SAMS-009-003]
// Stores Open Registration data including selected subjects,
// registration status, approval status, and rejection reason.
class Registration {
  final int registrationID;
  final int userID;
  final int subjectID;
  final DateTime registrationDate;
  final String registrationStatus; // Pending, Approved, Rejected
  final String? rejectionReason;
  final int? approvedBy;

  const Registration({
    required this.registrationID,
    required this.userID,
    required this.subjectID,
    required this.registrationDate,
    required this.registrationStatus,
    this.rejectionReason,
    this.approvedBy,
  });

  // SDD: toMap()
  Map<String, dynamic> toMap() => {
    'registrationID': registrationID,
    'userID': userID,
    'subjectID': subjectID,
    'registrationDate': Timestamp.fromDate(registrationDate),
    'registrationStatus': registrationStatus,
    'rejectionReason': rejectionReason,
    'approvedBy': approvedBy,
  };

  // SDD: fromMap()
  factory Registration.fromMap(Map<String, dynamic> map) => Registration(
    registrationID: map['registrationID'] as int,
    userID: map['userID'] as int,
    subjectID: map['subjectID'] as int,
    registrationDate: (map['registrationDate'] as Timestamp).toDate(),
    registrationStatus: map['registrationStatus'] as String,
    rejectionReason: map['rejectionReason'] as String?,
    approvedBy: map['approvedBy'] as int?,
  );

  factory Registration.fromFirestore(DocumentSnapshot doc) =>
      Registration.fromMap(doc.data() as Map<String, dynamic>);
}
