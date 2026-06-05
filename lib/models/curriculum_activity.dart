import 'package:cloud_firestore/cloud_firestore.dart';

// CurriculumActivity [PKG-SAMS-009-007 / PKG-SAMS-005-012]
// Stores curriculum activity data including activity details,
// participation records, slots, attendance records, and credit claims.
class CurriculumActivity {
  final int activityID;
  final String activityName;
  final String description;
  final String venue;
  final DateTime activityDate;
  final String activityTime;
  final int currentCapacity;
  final int maxCapacity;
  final int creditHour;
  final String? claimStatus; // Pending, Approved, Rejected
  final int? approvedBy;

  const CurriculumActivity({
    required this.activityID,
    required this.activityName,
    required this.description,
    required this.venue,
    required this.activityDate,
    required this.activityTime,
    required this.currentCapacity,
    required this.maxCapacity,
    required this.creditHour,
    this.claimStatus,
    this.approvedBy,
  });

  // Derived helper — slot capacity check used by joinActivity() in SRS rule
  bool get isFull => currentCapacity >= maxCapacity;

  // SDD: toMap() — Converts the curriculum object to a map for storage
  Map<String, dynamic> toMap() => {
    'activityID': activityID,
    'activityName': activityName,
    'description': description,
    'venue': venue,
    'activityDate': Timestamp.fromDate(activityDate),
    'activityTime': activityTime,
    'currentCapacity': currentCapacity,
    'maxCapacity': maxCapacity,
    'creditHour': creditHour,
    'claimStatus': claimStatus,
    'approvedBy': approvedBy,
  };

  // SDD: fromMap() — Creates a curriculum object from a map
  factory CurriculumActivity.fromMap(Map<String, dynamic> map) =>
      CurriculumActivity(
        activityID: map['activityID'] as int,
        activityName: map['activityName'] as String,
        description: map['description'] as String,
        venue: map['venue'] as String,
        activityDate: (map['activityDate'] as Timestamp).toDate(),
        activityTime: map['activityTime'] as String,
        currentCapacity: map['currentCapacity'] as int,
        maxCapacity: map['maxCapacity'] as int,
        creditHour: map['creditHour'] as int,
        claimStatus: map['claimStatus'] as String?,
        approvedBy: map['approvedBy'] as int?,
      );

  factory CurriculumActivity.fromFirestore(DocumentSnapshot doc) =>
      CurriculumActivity.fromMap(doc.data() as Map<String, dynamic>);
}
