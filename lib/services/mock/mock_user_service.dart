import 'dart:io';

import 'package:warisan_kating/services/user_service.dart';
import 'package:warisan_kating/shared/models/user_model.dart';

/// In-memory mock for user operations.
class MockUserService implements UserService {
  final Map<String, User> _users = {
    'user-1': const User(
      id: 'user-1',
      name: 'Andi Pratama',
      contact: '081234567890',
      email: 'andi@student.uns.ac.id',
      studyProgram: 'Informatika',
    ),
    'user-2': const User(
      id: 'user-2',
      name: 'Budi Santoso',
      contact: '089876543210',
      email: 'budi@student.uns.ac.id',
      studyProgram: 'Teknik Elektro',
    ),
  };

  @override
  Future<User?> getUserById(String id) async => _users[id];

  @override
  Future<void> createUser(User user) async => _users[user.id] = user;

  @override
  Future<void> updateUser(User user) async => _users[user.id] = user;

  @override
  Future<String> uploadAvatar(String userId, File imageFile) async =>
      'https://via.placeholder.com/150?u=$userId';
}
