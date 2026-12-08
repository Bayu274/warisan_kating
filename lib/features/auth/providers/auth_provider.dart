import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:warisan_kating/services/auth_service.dart';
import 'package:warisan_kating/services/user_service.dart';
import 'package:warisan_kating/shared/models/user_model.dart';

/// Holds current authenticated/demo user state and syncs profile data.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this.authService,
    required this.userService,
  }) {
    _sub = authService.authStateChanges().listen(_onAuthChanged);
  }

  final AuthService authService;
  final UserService userService;
  StreamSubscription<User?>? _sub;

  User? _user;
  bool _loading = false;
  bool _isDemo = false;
  bool _authOpInProgress = false;

  User? get user => _user;
  String? get currentUserId => _user?.id;
  bool get isLoggedIn => _user != null;
  bool get isDemo => _isDemo;
  bool get loading => _loading;

  Future<void> _onAuthChanged(User? authUser) async {
    if (authUser == null) {
      if (!_isDemo) {
        _user = null;
        notifyListeners();
      }
      return;
    }

    if (_authOpInProgress) return;

    _isDemo = false;
    _user = authUser;
    notifyListeners();

    try {
      final profile = await userService.getUserById(authUser.id);
      if (_user?.id != authUser.id) return;
      if (profile != null) {
        _user = profile;
      } else {
        await userService.createUser(authUser);
      }
      notifyListeners();
    } catch (_) {
      // Keep minimal auth user if Firestore users collection is unreachable.
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _authOpInProgress = true;
    try {
      final authUser = await authService.signInWithEmail(
        email: email,
        password: password,
      );
      _isDemo = false;
      final profile = await _safeFetchProfile(authUser.id);
      _user = profile ?? authUser;
      notifyListeners();
    } finally {
      _authOpInProgress = false;
      _setLoading(false);
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    String studyProgram = '',
    String contact = '',
  }) async {
    _setLoading(true);
    _authOpInProgress = true;
    try {
      final created = await authService.signUpWithEmail(
        name: name,
        email: email,
        password: password,
        studyProgram: studyProgram,
        contact: contact,
      );
      _isDemo = false;
      _user = created;
      try {
        await userService.createUser(created);
      } catch (_) {}
      notifyListeners();
    } finally {
      _authOpInProgress = false;
      _setLoading(false);
    }
  }

  /// Signs in with a local demo student account when offline or before Auth setup.
  Future<void> signInDemo({
    String id = 'demo-mahasiswa',
    String name = 'Mahasiswa Demo',
    String studyProgram = 'Informatika',
  }) async {
    final demoUser = User(
      id: id,
      name: name,
      contact: '081200000000',
      email: 'demo@student.uns.ac.id',
      studyProgram: studyProgram,
    );
    _isDemo = true;
    _user = demoUser;
    try {
      await userService.createUser(demoUser);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String contact,
    required String studyProgram,
  }) async {
    final current = _user;
    if (current == null) return;
    _setLoading(true);
    try {
      final updated = current.copyWith(
        name: name.trim(),
        contact: contact.trim(),
        studyProgram: studyProgram.trim(),
      );
      await userService.updateUser(updated);
      _user = updated;
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateAvatar(File imageFile) async {
    final current = _user;
    if (current == null) return;
    _setLoading(true);
    try {
      final url = await userService.uploadAvatar(current.id, imageFile);
      final updated = current.copyWith(photoUrl: url);
      await userService.updateUser(updated);
      _user = updated;
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      _isDemo = false;
      await authService.signOut();
      _user = null;
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<User?> _safeFetchProfile(String id) async {
    try {
      return await userService.getUserById(id);
    } catch (_) {
      return null;
    }
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
