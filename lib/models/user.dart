import 'package:cloud_firestore/cloud_firestore.dart';

// User [PKG-SAMS-009-001]
// Stores and retrieves user data. Roles: Student, Lecturer,
// Faculty Registrar, Treasury, Pusat ADAB.
class User {
  final int userID;
  final String fullName;
  final String umpsaID;
  final String email;
  final String password;
  final String role;
  final String? phoneNumber;
  final String? profileStatus;

  const User({
    required this.userID,
    required this.fullName,
    required this.umpsaID,
    required this.email,
    required this.password,
    required this.role,
    this.phoneNumber,
    this.profileStatus,
  });

  // SDD: toMap() — Converts the User object to a map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'userID': userID,
      'fullName': fullName,
      'umpsaID': umpsaID,
      'email': email,
      'password': password,
      'role': role,
      'phoneNumber': phoneNumber,
      'profileStatus': profileStatus,
    };
  }

  // SDD: fromMap() — Creates a User object from a Firestore document map
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      userID: map['userID'] as int,
      fullName: map['fullName'] as String,
      umpsaID: map['umpsaID'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      role: map['role'] as String,
      phoneNumber: map['phoneNumber'] as String?,
      profileStatus: map['profileStatus'] as String?,
    );
  }

  factory User.fromFirestore(DocumentSnapshot doc) {
    return User.fromMap(doc.data() as Map<String, dynamic>);
  }

  User copyWith({
    int? userID,
    String? fullName,
    String? umpsaID,
    String? email,
    String? password,
    String? role,
    String? phoneNumber,
    String? profileStatus,
  }) {
    return User(
      userID: userID ?? this.userID,
      fullName: fullName ?? this.fullName,
      umpsaID: umpsaID ?? this.umpsaID,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileStatus: profileStatus ?? this.profileStatus,
    );
  }
}
