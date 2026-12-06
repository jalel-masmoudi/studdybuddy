import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/app_user_model.dart';

/// Firebase-backed implementation of [AuthRepository].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, Object?>> get _users =>
      _firestore.collection('users');

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(
    (user) =>
        user == null ? null : AppUserModel.fromFirebaseUser(user).toEntity(),
  );

  @override
  AppUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null) {
      return null;
    }
    return AppUserModel.fromFirebaseUser(user).toEntity();
  }

  @override
  Future<AppUser> fetchCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Please sign in to continue.');
    }

    try {
      final snapshot = await _users.doc(user.uid).get();
      final data = snapshot.data();
      if (data != null) {
        return AppUserModel.fromMap(user.uid, data).toEntity();
      }
      return AppUserModel.fromFirebaseUser(user).toEntity();
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    }
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Unable to sign in. Try again.');
      }
      return AppUserModel.fromFirebaseUser(user).toEntity();
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e, isSignIn: true);
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    }
  }

  @override
  Future<AppUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e, isSignIn: false);
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    }

    final user = credential.user;
    if (user == null) {
      throw const AuthFailure('Could not create your account. Try again.');
    }

    final model = AppUserModel(
      id: user.uid,
      email: email,
      displayName: displayName,
    );

    try {
      await _writeUserProfileWithRetry(user.uid, model);
      await user.updateDisplayName(displayName);
      return model.toEntity();
    } on Failure {
      await _safeSignOut();
      rethrow;
    } on FirebaseAuthException catch (e) {
      await _safeSignOut();
      throw _mapAuthException(e, isSignIn: false);
    } on FirebaseException catch (e) {
      await _safeSignOut();
      throw _mapFirestoreException(e);
    }
  }

  Future<void> _writeUserProfileWithRetry(
    String uid,
    AppUserModel model,
  ) async {
    try {
      await _users.doc(uid).set(model.toCreateMap());
    } on FirebaseException {
      // Retry once per F1 spec so transient network blips do not strand accounts.
      try {
        await _users.doc(uid).set(model.toCreateMap());
      } on FirebaseException catch (e) {
        throw _mapFirestoreException(e);
      }
    }
  }

  Future<void> _safeSignOut() async {
    try {
      await _auth.signOut();
    } on FirebaseException {
      // Keep the original profile write failure as the surfaced error.
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      // Avoid enumerating whether an account exists for the supplied address.
      if (e.code == 'user-not-found') {
        return;
      }
      throw _mapAuthException(e, isSignIn: false);
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    }
  }

  @override
  Future<AppUser> updateDisplayName({required String displayName}) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Please sign in to continue.');
    }

    try {
      final docRef = _users.doc(user.uid);
      try {
        await docRef.update(<String, Object?>{'displayName': displayName});
      } on FirebaseException catch (e) {
        if (e.code != 'not-found') {
          rethrow;
        }
        final repairModel = AppUserModel(
          id: user.uid,
          email: user.email ?? '',
          displayName: displayName,
        );
        await docRef.set(repairModel.toCreateMap());
      }
      await user.updateDisplayName(displayName);
      return AppUser(
        id: user.uid,
        email: user.email ?? '',
        displayName: displayName,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e, isSignIn: false);
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    }
  }

  Failure _mapAuthException(
    FirebaseAuthException exception, {
    required bool isSignIn,
  }) {
    switch (exception.code) {
      case 'network-request-failed':
        return const NetworkFailure('No connection. Try again.');
      case 'too-many-requests':
        return const AuthFailure('Too many attempts. Wait a moment.');
      case 'email-already-in-use':
        return const AuthFailure('This email is already used');
      case 'weak-password':
        return const AuthFailure(
          'Password is too weak. Use at least 8 characters.',
        );
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        if (isSignIn) {
          return const AuthFailure('Wrong email or password');
        }
        return const AuthFailure('Enter a valid email address.');
      case 'user-disabled':
        return const AuthFailure('This account has been disabled.');
      default:
        return const AuthFailure('Authentication failed. Try again.');
    }
  }

  Failure _mapFirestoreException(FirebaseException exception) {
    if (exception.code == 'unavailable' ||
        exception.code == 'deadline-exceeded') {
      return const NetworkFailure('No connection. Try again.');
    }
    return const AuthFailure('Could not save profile data. Try again.');
  }
}
