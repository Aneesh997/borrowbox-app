import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService._();
  static final instance = AuthService._();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Streams sign-in and sign-out changes from Firebase Authentication.
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  // Returns the currently signed-in Firebase user, if one exists.
  User? get currentUser => _auth.currentUser;

  // Creates an account and stores the matching user profile in Firestore.
  Future<void> register(
      {required String name,
      required String email,
      required String password,
      required String community}) async {
    final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    await credential.user!.updateDisplayName(name.trim());
    await _db.collection('users').doc(credential.user!.uid).set({
      'uid': credential.user!.uid,
      'fullName': name.trim(),
      'email': email.trim().toLowerCase(),
      'profileImageUrl': null,
      'phoneNumber': null,
      'community': community.trim(),
      'averageRating': 0.0,
      'successfulLendingTransactions': 0,
      'reliabilityScore': 100,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Signs in with the supplied email and password.
  Future<void> signIn({required String email, required String password}) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  // Requests a password reset email from Firebase Authentication.
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());
  // Signs the current user out of Firebase Authentication.
  Future<void> signOut() => _auth.signOut();
}
