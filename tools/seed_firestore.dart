// Firestore Seed Script — SAMS Prototype
// Populates test data for all collections needed by the prototype.
//
// HOW TO RUN (after Firebase is configured):
//   dart run tools/seed_firestore.dart
//
// Requires: firebase_options.dart to exist (run `flutterfire configure` first)

// ignore_for_file: avoid_print
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sams/firebase_options.dart';

Future<void> main() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final db = FirebaseFirestore.instance;
  print('Connected to Firestore. Seeding data...\n');

  // ── users ─────────────────────────────────────────────────────────
  final users = [
    {
      'userID': 1001,
      'fullName': 'Ahmad bin Abdullah',
      'umpsaID': 'CA21001',
      'email': 'ahmad@umpsa.edu.my',
      'password': 'Test@1234',
      'role': 'Student',
      'phoneNumber': '0123456789',
      'profileStatus': 'Active',
    },
    {
      'userID': 1002,
      'fullName': 'Dr. Siti Aminah',
      'umpsaID': 'ST10001',
      'email': 'siti.aminah@umpsa.edu.my',
      'password': 'Test@1234',
      'role': 'Lecturer',
      'phoneNumber': '0198765432',
      'profileStatus': 'Active',
    },
    {
      'userID': 1003,
      'fullName': 'Encik Hafiz Registrar',
      'umpsaID': 'REG0001',
      'email': 'hafiz.registrar@umpsa.edu.my',
      'password': 'Test@1234',
      'role': 'Faculty Registrar',
      'phoneNumber': '0111234567',
      'profileStatus': 'Active',
    },
    {
      'userID': 1004,
      'fullName': 'Puan Nora Treasury',
      'umpsaID': 'TRE0001',
      'email': 'nora.treasury@umpsa.edu.my',
      'password': 'Test@1234',
      'role': 'Treasury',
      'phoneNumber': '0139876543',
      'profileStatus': 'Active',
    },
    {
      'userID': 1005,
      'fullName': 'Encik Razif ADAB',
      'umpsaID': 'ADB0001',
      'email': 'razif.adab@umpsa.edu.my',
      'password': 'Test@1234',
      'role': 'Pusat ADAB',
      'phoneNumber': '0127654321',
      'profileStatus': 'Active',
    },
  ];

  for (final u in users) {
    await db.collection('users').doc(u['userID'].toString()).set(u);
    print('  users/${u['userID']} (${u['role']}) — OK');
  }

  // ── tuition_fees ──────────────────────────────────────────────────
  final fees = [
    {
      'tuitionFeeID': 1,
      'studentID': 1001,
      'totalAmount': 3500.00,
      'paidAmount': 0.00,
      'outstandingAmount': 3500.00,
      'paymentStatus': 'Unpaid',
      'paymentDate': null,
    },
  ];

  for (final f in fees) {
    await db
        .collection('tuition_fees')
        .doc(f['studentID'].toString())
        .set(f);
    print('  tuition_fees/${f['studentID']} — OK');
  }

  // ── calendar ──────────────────────────────────────────────────────
  final now = DateTime.now();
  final semesterCalendar = {
    'currentWeek': 3,
    'registrationStart': Timestamp.fromDate(now),
    'registrationEnd':
        Timestamp.fromDate(now.add(const Duration(days: 14))),
  };

  await db
      .collection('calendar')
      .doc('current_semester')
      .set(semesterCalendar);
  print('  calendar/current_semester (week 3, reg open) — OK');

  // ── subjects ──────────────────────────────────────────────────────
  final subjects = [
    {
      'subjectID': 101,
      'subjectCode': 'BIT21203',
      'subjectName': 'Data Structures & Algorithms',
      'creditHour': 3,
      'section': 'A',
      'labGroup': null,
      'subjectStatus': 'Available',
    },
    {
      'subjectID': 102,
      'subjectCode': 'BIT21303',
      'subjectName': 'Database Systems',
      'creditHour': 3,
      'section': 'B',
      'labGroup': 'L1',
      'subjectStatus': 'Available',
    },
    {
      'subjectID': 103,
      'subjectCode': 'BIT31403',
      'subjectName': 'Software Engineering',
      'creditHour': 3,
      'section': 'A',
      'labGroup': null,
      'subjectStatus': 'Available',
    },
    {
      'subjectID': 104,
      'subjectCode': 'BIT31503',
      'subjectName': 'Mobile Application Development',
      'creditHour': 3,
      'section': 'A',
      'labGroup': 'L2',
      'subjectStatus': 'Available',
    },
  ];

  for (final s in subjects) {
    await db
        .collection('subjects')
        .doc(s['subjectID'].toString())
        .set(s);
    print('  subjects/${s['subjectID']} (${s['subjectCode']}) — OK');
  }

  // ── curriculum_activities ─────────────────────────────────────────
  final activities = [
    {
      'activityID': 201,
      'activityName': 'Explorace UMPSA 2026',
      'description': 'Annual university exploration activity for students.',
      'venue': 'UMPSA Main Field',
      'activityDate':
          Timestamp.fromDate(now.add(const Duration(days: 7))),
      'activityTime': '08:00 AM - 12:00 PM',
      'currentCapacity': 12,
      'maxCapacity': 50,
      'creditHour': 2,
      'claimStatus': null,
      'approvedBy': null,
    },
    {
      'activityID': 202,
      'activityName': 'Blood Donation Drive',
      'description': 'Voluntary blood donation campaign by UMPSA health club.',
      'venue': 'UMPSA Health Centre',
      'activityDate':
          Timestamp.fromDate(now.add(const Duration(days: 14))),
      'activityTime': '09:00 AM - 03:00 PM',
      'currentCapacity': 5,
      'maxCapacity': 30,
      'creditHour': 1,
      'claimStatus': null,
      'approvedBy': null,
    },
    {
      'activityID': 203,
      'activityName': 'Community Clean-Up',
      'description': 'Environmental clean-up activity around campus area.',
      'venue': 'UMPSA Campus Ground',
      'activityDate':
          Timestamp.fromDate(now.add(const Duration(days: 21))),
      'activityTime': '07:30 AM - 11:00 AM',
      'currentCapacity': 0,
      'maxCapacity': 40,
      'creditHour': 2,
      'claimStatus': null,
      'approvedBy': null,
    },
  ];

  for (final a in activities) {
    await db
        .collection('curriculum_activities')
        .doc(a['activityID'].toString())
        .set(a);
    print(
        '  curriculum_activities/${a['activityID']} (${a['activityName']}) — OK');
  }

  print('\nAll seed data written successfully.');
  print('You can now log in with:');
  print('  Student:           ahmad@umpsa.edu.my        / Test@1234');
  print('  Lecturer:          siti.aminah@umpsa.edu.my  / Test@1234');
  print('  Faculty Registrar: hafiz.registrar@umpsa.edu.my / Test@1234');
  print('  Treasury:          nora.treasury@umpsa.edu.my   / Test@1234');
  print('  Pusat ADAB:        razif.adab@umpsa.edu.my      / Test@1234');
  print('\nNote: Create each account via Sign-Up first, then log in.');
}
