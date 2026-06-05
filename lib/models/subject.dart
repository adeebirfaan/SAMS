import 'package:cloud_firestore/cloud_firestore.dart';

// Subject [PKG-SAMS-009-004]
// Stores academic and curriculum subject data including course code,
// section, credit hours, prerequisites, and subject status.
class Subject {
  final int subjectID;
  final String subjectCode;
  final String subjectName;
  final int creditHour;
  final String? section;
  final String? labGroup;
  final String? subjectStatus; // Available, Unavailable

  const Subject({
    required this.subjectID,
    required this.subjectCode,
    required this.subjectName,
    required this.creditHour,
    this.section,
    this.labGroup,
    this.subjectStatus,
  });

  // SDD: toMap()
  Map<String, dynamic> toMap() => {
    'subjectID': subjectID,
    'subjectCode': subjectCode,
    'subjectName': subjectName,
    'creditHour': creditHour,
    'section': section,
    'labGroup': labGroup,
    'subjectStatus': subjectStatus,
  };

  // SDD: fromMap()
  factory Subject.fromMap(Map<String, dynamic> map) => Subject(
    subjectID: map['subjectID'] as int,
    subjectCode: map['subjectCode'] as String,
    subjectName: map['subjectName'] as String,
    creditHour: map['creditHour'] as int,
    section: map['section'] as String?,
    labGroup: map['labGroup'] as String?,
    subjectStatus: map['subjectStatus'] as String?,
  );

  factory Subject.fromFirestore(DocumentSnapshot doc) =>
      Subject.fromMap(doc.data() as Map<String, dynamic>);
}
