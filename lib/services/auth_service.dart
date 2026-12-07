import 'package:warisan_kating/shared/models/user_model.dart';

/// Contract for authentication operations.
abstract class AuthService {
  /// Emits the signed-in [User] (minimal identity from auth) or `null`.
  Stream<User?> authStateChanges();

  /// Synchronously returns the currently authenticated user, if any.
  User? get currentUser;

  /// Signs in with email and password.
  Future<User> signInWithEmail({
    required String email,
    required String password,
  });

  /// Registers a new account and returns the created [User].
  Future<User> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    String studyProgram = '',
    String contact = '',
  });

  Future<void> signOut();
}
