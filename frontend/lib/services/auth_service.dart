import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream of auth state changes (used to automatically route/update screens)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current authenticated user
  User? get currentUser => _auth.currentUser;

  // Sign In with Google
  Future<User?> signInWithGoogle() async {
    try {
      // In version 7.x, use GoogleSignIn.instance and call authenticate()
      final googleUser = await GoogleSignIn.instance.authenticate();

      // In version 7.x, authentication is a synchronous getter
      final googleAuth = googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      debugPrint("Error signing in with Google: $e");
      rethrow;
    }
  }

  // Register with Email and Password
  Future<User?> signUpWithEmailAndPassword(
      String email, String password, String name) async {
    try {
      final UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);
      
      // Update the user's name profile
      if (userCredential.user != null) {
        await userCredential.user!.updateDisplayName(name);
        await userCredential.user!.reload();
      }
      return _auth.currentUser;
    } catch (e) {
      debugPrint("Error registering with Email/Password: $e");
      rethrow;
    }
  }

  // Sign In with Email and Password
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final UserCredential userCredential = await _auth
          .signInWithEmailAndPassword(email: email, password: password);
      return userCredential.user;
    } catch (e) {
      debugPrint("Error signing in with Email/Password: $e");
      rethrow;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
      await _auth.signOut();
    } catch (e) {
      debugPrint("Error signing out: $e");
      rethrow;
    }
  }
}