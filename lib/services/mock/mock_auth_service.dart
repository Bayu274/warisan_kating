import 'dart:async';

import 'package:uuid/uuid.dart';
import 'package:warisan_kating/services/auth_service.dart';
import 'package:warisan_kating/shared/models/user_model.dart';

/// In-memory mock [AuthService] for widget/unit tests and offline UI development.
class MockAuthService implements AuthService {
  MockAuthService({User? initialUser}) : _current = initialUser;

  static const _uuid = Uuid();
  final StreamController<User?> _ctrl = StreamController<User?>.broadcast();
  final Map<String, ({String password, User user})> _accounts = {};

  User? _current;

  @override
  Stream<User?> authStateChanges() async* {
    yield _current;
    yield* _ctrl.stream;
  }

  @override
  User? get currentUser => _current;

  @override
  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final key = email.trim().toLowerCase();
    final entry = _accounts[key];
    if (entry == null || entry.password != password) {
      throw Exception('Email atau kata sandi salah.');
    }
    _current = entry.user;
    _ctrl.add(_current);
    return entry.user;
  }

  @override
  Future<User> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    String studyProgram = '',
    String contact = '',
  }) async {
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw Exception('Email sudah terdaftar.');
    }
    final user = User(
      id: _uuid.v4(),
      name: name.trim(),
      contact: contact.trim(),
      email: email.trim(),
      studyProgram: studyProgram.trim(),
    );
    _accounts[key] = (password: password, user: user);
    _current = user;
    _ctrl.add(_current);
    return user;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _ctrl.add(null);
  }
}
