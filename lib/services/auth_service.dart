import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'dart:async';

class AuthService extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;
  User? user;
  late final StreamSubscription<User?> _sub;

  AuthService() {
    user = _auth.currentUser;
    _sub = _auth.authStateChanges().listen((u) {
      user = u;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  bool get isSignedIn => user != null;

  // Each method returns null on success, or an error message to show.
  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    }
  }

  Future<String?> signUp(String name, String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user!.updateDisplayName(name.trim());
      await _db.collection('users').doc(cred.user!.uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'waterGoalMl': 2000,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await cred.user!.reload();
      user = _auth.currentUser;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    } catch (_) {
      return 'Something went wrong. Please try again.';
    }
  }

  Future<String?> sendReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    }
  }

  Future<void> signOut() => _auth.signOut();

  // ---- Account management (used by the Profile screens) ----

  Future<String?> updateName(String name) async {
    try {
      await _auth.currentUser!.updateDisplayName(name.trim());
      await _auth.currentUser!.reload();
      user = _auth.currentUser;
      notifyListeners();
      return null;
    } catch (_) {
      return 'Something went wrong. Please try again.';
    }
  }

  Future<String?> reauth(String password) async {
    final u = _auth.currentUser;
    if (u == null || u.email == null) return 'Please sign in again.';
    try {
      await u.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: u.email!, password: password),
      );
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
        return 'That password is not correct.';
      }
      return _message(e);
    }
  }

  Future<String?> changePassword(String current, String next) async {
    final err = await reauth(current);
    if (err != null) return err;
    try {
      await _auth.currentUser!.updatePassword(next);
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    }
  }

  Future<String?> changeEmail(String newEmail, String password) async {
    final err = await reauth(password);
    if (err != null) return err;
    try {
      await _auth.currentUser!.verifyBeforeUpdateEmail(newEmail.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    }
  }

  Future<String?> sendVerification() async {
    try {
      await _auth.currentUser!.sendEmailVerification();
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    }
  }

  Future<String?> deleteUser() async {
    try {
      await _auth.currentUser!.delete();
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    }
  }

  String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Email or password is not correct.';
      case 'email-already-in-use':
        return 'This email already has an account.';
      case 'weak-password':
        return 'Please choose a stronger password.';
      case 'invalid-email':
        return 'Please check your email address.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'requires-recent-login':
        return 'For your security, please sign out, sign in again and retry.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
