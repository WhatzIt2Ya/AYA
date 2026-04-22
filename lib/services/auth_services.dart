import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String displayName,
    required String familyId,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await cred.user!.updateDisplayName(displayName);

    await _db.collection("users").doc(cred.user!.uid).set({
      "displayName": displayName,
      "familyId": familyId,
      "status": "offline",
      "lastToggled": FieldValue.serverTimestamp(),
      "fcmToken": "",
    });

    return cred;
  }

  Future<void> signOut() => _auth.signOut();
}
