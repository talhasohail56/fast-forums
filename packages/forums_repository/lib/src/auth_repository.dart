// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'package:firebase_auth/firebase_auth.dart';

import 'models/forum_user.dart';

class AuthFailure implements Exception {
  AuthFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

ForumUser _mapUser(User? user) {
  if (user == null) return ForumUser.empty;
  return ForumUser(
    id: user.uid,
    email: user.email ?? '',
    displayName: user.displayName,
  );
}

String _humanize(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-email':
      return 'That email address looks invalid.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Incorrect email or password.';
    case 'email-already-in-use':
      return 'An account already exists for that email.';
    case 'weak-password':
      return 'Password is too weak (min 6 characters).';
    case 'network-request-failed':
      return 'Network error — check your connection.';
    default:
      return e.message ?? 'Authentication failed.';
  }
}

class AuthRepository {
  AuthRepository({FirebaseAuth? firebaseAuth})
      : _auth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  Stream<ForumUser> get user => _auth.authStateChanges().map(_mapUser);

  ForumUser get currentUser => _mapUser(_auth.currentUser);

  Future<ForumUser> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(displayName.trim());
      await cred.user?.reload();
      return _mapUser(_auth.currentUser);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_humanize(e));
    }
  }

  Future<ForumUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _mapUser(cred.user);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_humanize(e));
    }
  }

  Future<void> signOut() => _auth.signOut();
}
