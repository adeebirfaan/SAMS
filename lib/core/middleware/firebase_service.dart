import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user.dart' as sams;

// FirebaseService [PKG-SAMS-010-001]
// Handles authentication, user session management, cloud database
// synchronization, and role-based access management.
class FirebaseService {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- AUTH METHODS ---

  // SDD: submitLogin() — Called by LoginPage and UserAccessController
  Future<fb.UserCredential?> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
          email: email, password: password);
    } on fb.FirebaseAuthException {
      rethrow;
    }
  }

  // SDD: submitRegistration() — Called by RegisterPage and UserAccessController
  Future<fb.UserCredential?> signUp(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
    } on fb.FirebaseAuthException {
      rethrow;
    }
  }

  // SDD: requestLogout() — Called by UserAccessController
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // SDD: checkActiveSession() — Called by SplashPage
  fb.User? get currentUser => _auth.currentUser;

  // --- FIRESTORE USER METHODS ---

  // SDD: saveProfileChanges() — Saves user record to Firestore
  Future<void> saveUser(sams.User user) async {
    try {
      await _db
          .collection('users')
          .doc(user.userID.toString())
          .set(user.toMap());
    } on FirebaseException {
      rethrow;
    }
  }

  // SDD: fetchUserDetails() — Called by ProfilePage and SplashPage
  Future<sams.User?> getUser(int userID) async {
    try {
      final doc = await _db.collection('users').doc(userID.toString()).get();
      if (!doc.exists) return null;
      return sams.User.fromFirestore(doc);
    } on FirebaseException {
      rethrow;
    }
  }

  // SDD: fetchUserRole() — Called by SplashPage to determine dashboard route
  Future<String?> getUserRole(int userID) async {
    final user = await getUser(userID);
    return user?.role;
  }

  // --- GENERIC FIRESTORE HELPERS ---

  Future<void> setDocument(
      String collection, String docId, Map<String, dynamic> data) async {
    try {
      await _db.collection(collection).doc(docId).set(data);
    } on FirebaseException {
      rethrow;
    }
  }

  Future<DocumentSnapshot?> getDocument(
      String collection, String docId) async {
    try {
      final doc = await _db.collection(collection).doc(docId).get();
      return doc.exists ? doc : null;
    } on FirebaseException {
      rethrow;
    }
  }

  Future<QuerySnapshot> getCollection(String collection) async {
    try {
      return await _db.collection(collection).get();
    } on FirebaseException {
      rethrow;
    }
  }

  Future<QuerySnapshot> queryWhere(
      String collection, String field, dynamic value) async {
    try {
      return await _db
          .collection(collection)
          .where(field, isEqualTo: value)
          .get();
    } on FirebaseException {
      rethrow;
    }
  }

  Future<void> updateDocument(
      String collection, String docId, Map<String, dynamic> data) async {
    try {
      await _db.collection(collection).doc(docId).update(data);
    } on FirebaseException {
      rethrow;
    }
  }
}
