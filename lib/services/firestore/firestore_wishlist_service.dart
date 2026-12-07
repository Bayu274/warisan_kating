import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:warisan_kating/core/constants/app_constants.dart';
import 'package:warisan_kating/services/wishlist_service.dart';
import 'package:warisan_kating/shared/models/wishlist_watch_model.dart';

/// Production [WishlistService] backed by Cloud Firestore.
class FirestoreWishlistService implements WishlistService {
  FirestoreWishlistService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  static const _uuid = Uuid();

  CollectionReference<Map<String, dynamic>> get _wishlists =>
      _db.collection(AppConstants.wishlistsCollection);

  CollectionReference<Map<String, dynamic>> get _watches =>
      _db.collection(AppConstants.watchesCollection);

  @override
  Stream<Set<String>> bookmarkedIdsStream(String userId) {
    if (userId.trim().isEmpty) return Stream.value(const <String>{});
    return _wishlists.doc(userId).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return const <String>{};
      final ids = List<String>.from(data['itemIds'] as List? ?? const []);
      return ids.toSet();
    }).handleError((Object e) {
      throw Exception('Gagal memuat wishlist: $e');
    });
  }

  @override
  Future<void> toggleBookmark(String userId, String itemId) async {
    if (userId.trim().isEmpty || itemId.trim().isEmpty) return;
    try {
      final docRef = _wishlists.doc(userId);
      await _db.runTransaction((tx) async {
        final snap = await tx.get(docRef);
        final current = List<String>.from(
          snap.data()?['itemIds'] as List? ?? const [],
        );
        if (current.contains(itemId)) {
          current.remove(itemId);
        } else {
          current.add(itemId);
        }
        tx.set(docRef, {'itemIds': current}, SetOptions(merge: true));
      });
    } on FirebaseException catch (e) {
      throw Exception('Gagal memperbarui wishlist: ${e.message}');
    }
  }

  @override
  Stream<List<KeywordWatch>> watchesStream(String userId) {
    if (userId.trim().isEmpty) return Stream.value(const <KeywordWatch>[]);
    return _watches.where('userId', isEqualTo: userId).snapshots().map((snap) {
      final list = snap.docs
          .map((d) => KeywordWatch.fromMap(d.data()))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    }).handleError((Object e) {
      throw Exception('Gagal memuat pantauan kata kunci: $e');
    });
  }

  @override
  Future<void> addWatch(String userId, String keyword) async {
    final trimmed = keyword.trim();
    if (userId.trim().isEmpty || trimmed.isEmpty) return;
    try {
      final watch = KeywordWatch(
        id: _uuid.v4(),
        userId: userId,
        keyword: trimmed,
        createdAt: DateTime.now(),
      );
      await _watches.doc(watch.id).set(watch.toMap());
    } on FirebaseException catch (e) {
      throw Exception('Gagal menambah kata kunci: ${e.message}');
    }
  }

  @override
  Future<void> removeWatch(String watchId) async {
    try {
      await _watches.doc(watchId).delete();
    } on FirebaseException catch (e) {
      throw Exception('Gagal menghapus kata kunci: ${e.message}');
    }
  }
}
