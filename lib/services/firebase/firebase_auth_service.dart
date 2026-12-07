import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:warisan_kating/core/constants/app_constants.dart';
import 'package:warisan_kating/services/auth_service.dart';
import 'package:warisan_kating/shared/models/user_model.dart';

/// Production [AuthService] backed by Firebase Authentication.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({fb.FirebaseAuth? auth})
      : _auth = auth ?? fb.FirebaseAuth.instance;

  final fb.FirebaseAuth _auth;

  User? _toUser(fb.User? fbUser) {
    if (fbUser == null) return null;
    final email = fbUser.email ?? '';
    final fallbackName = email.contains('@') ? email.split('@').first : 'Mahasiswa';
    return User(
      id: fbUser.uid,
      name: (fbUser.displayName != null && fbUser.displayName!.trim().isNotEmpty)
          ? fbUser.displayName!
          : fallbackName,
      contact: '',
      email: email,
      photoUrl: fbUser.photoURL ?? '',
    );
  }

  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges().map(_toUser);

  @override
  User? get currentUser => _toUser(_auth.currentUser);

  @override
  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth
          .signInWithEmailAndPassword(
            email: email.trim(),
            password: password,
          )
          .timeout(AppConstants.networkTimeout);
      final user = _toUser(cred.user);
      if (user == null) {
        throw Exception('Gagal mendapatkan data akun setelah login.');
      }
      return user;
    } on TimeoutException {
      throw Exception('Server autentikasi tidak merespons. Periksa koneksi internet.');
    } on fb.FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e));
    }
  }

  @override
  Future<User> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    String studyProgram = '',
    String contact = '',
  }) async {
    try {
      final cred = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          )
          .timeout(AppConstants.networkTimeout);
      final fbUser = cred.user;
      if (fbUser == null) {
        throw Exception('Gagal membuat akun.');
      }
      await fbUser.updateDisplayName(name.trim());
      return User(
        id: fbUser.uid,
        name: name.trim(),
        contact: contact.trim(),
        email: email.trim(),
        studyProgram: studyProgram.trim(),
        photoUrl: fbUser.photoURL ?? '',
      );
    } on TimeoutException {
      throw Exception('Server autentikasi tidak merespons. Periksa koneksi internet.');
    } on fb.FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  String _mapAuthError(fb.FirebaseAuthException e) {
    if ((e.message ?? '').contains('CONFIGURATION_NOT_FOUND')) {
      return 'Firebase Authentication belum diaktifkan. Aktifkan Email/Password di Firebase Console.';
    }
    return switch (e.code) {
      'user-not-found' || 'invalid-credential' => 'Email atau kata sandi salah.',
      'wrong-password' => 'Kata sandi salah.',
      'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk.',
      'invalid-email' => 'Format email tidak valid.',
      'weak-password' => 'Kata sandi minimal 6 karakter.',
      'operation-not-allowed' || 'configuration-not-found' =>
        'Firebase Authentication (Email/Password) belum diaktifkan di Firebase Console.',
      'network-request-failed' => 'Koneksi internet bermasalah. Coba lagi.',
      _ => e.message ?? 'Autentikasi gagal (${e.code}).',
    };
  }
}
