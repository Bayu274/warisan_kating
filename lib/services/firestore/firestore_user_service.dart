import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:warisan_kating/core/constants/app_constants.dart';
import 'package:warisan_kating/services/user_service.dart';
import 'package:warisan_kating/shared/models/user_model.dart';

/// Production [UserService] backed by Cloud Firestore and Firebase Storage.
class FirestoreUserService implements UserService {
  FirestoreUserService({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(AppConstants.usersCollection);

  @override
  Future<User?> getUserById(String id) async {
    if (id.trim().isEmpty) return null;
    try {
      final doc = await _col.doc(id).get();
      if (!doc.exists || doc.data() == null) return null;
      return User.fromMap(doc.data()!);
    } on FirebaseException catch (e) {
      throw Exception('Gagal memuat profil: ${e.message}');
    }
  }

  @override
  Future<void> createUser(User user) async {
    try {
      await _col
          .doc(user.id)
          .set(user.toMap(), SetOptions(merge: true))
          .timeout(AppConstants.networkTimeout);
    } on TimeoutException {
      throw Exception('Server tidak merespons. Pastikan Cloud Firestore aktif.');
    } on FirebaseException catch (e) {
      throw Exception('Gagal menyimpan profil: ${e.message}');
    }
  }

  @override
  Future<void> updateUser(User user) async {
    try {
      await _col
          .doc(user.id)
          .set(user.toMap(), SetOptions(merge: true))
          .timeout(AppConstants.networkTimeout);
    } on TimeoutException {
      throw Exception('Server tidak merespons. Pastikan Cloud Firestore aktif.');
    } on FirebaseException catch (e) {
      throw Exception('Gagal memperbarui profil: ${e.message}');
    }
  }

  Future<String> _toDataUri(File imageFile) async {
    if (await imageFile.length() > 700 * 1024) {
      throw Exception(
        'Ukuran foto terlalu besar (maks 700 KB setelah kompresi). Coba foto lain.',
      );
    }
    final bytes = await imageFile.readAsBytes();
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  }

  @override
  Future<String> uploadAvatar(String userId, File imageFile) async {
    if (!AppConstants.useFirebaseStorage) {
      return _toDataUri(imageFile);
    }
    try {
      final ref = _storage.ref('avatars/$userId.jpg');
      final snap = await ref
          .putFile(
            imageFile,
            SettableMetadata(contentType: 'image/jpeg'),
          )
          .timeout(const Duration(seconds: 25));
      return await snap.ref.getDownloadURL();
    } on FirebaseException {
      return _toDataUri(imageFile);
    } on TimeoutException {
      return _toDataUri(imageFile);
    }
  }
}
