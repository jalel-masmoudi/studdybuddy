import '../entities/app_user.dart';

/// Contract for student authentication and profile management.
abstract interface class AuthRepository {
  /// Emits the signed-in user or `null` whenever auth state changes.
  Stream<AppUser?> authStateChanges();

  /// Synchronously returns the currently signed-in user, if any.
  AppUser? get currentUser;

  /// Loads the current user's profile from persistent storage.
  Future<AppUser> fetchCurrentUser();

  /// Signs in an existing student with email and password.
  Future<AppUser> signIn({required String email, required String password});

  /// Creates a new student account and initializes their profile document.
  Future<AppUser> register({
    required String displayName,
    required String email,
    required String password,
  });

  /// Signs out the current student.
  Future<void> signOut();

  /// Triggers a password reset email if an account exists for [email].
  Future<void> sendPasswordReset({required String email});

  /// Updates the signed-in student's display name.
  Future<AppUser> updateDisplayName({required String displayName});
}
