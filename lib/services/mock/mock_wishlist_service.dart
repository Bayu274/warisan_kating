import 'dart:async';

import 'package:uuid/uuid.dart';
import 'package:warisan_kating/services/wishlist_service.dart';
import 'package:warisan_kating/shared/models/wishlist_watch_model.dart';

/// In-memory mock [WishlistService] for tests and offline previews.
class MockWishlistService implements WishlistService {
  static const _uuid = Uuid();

  final Map<String, Set<String>> _bookmarks = {};
  final List<KeywordWatch> _watches = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Stream<Set<String>> bookmarkedIdsStream(String userId) async* {
    yield Set<String>.from(_bookmarks[userId] ?? const <String>{});
    await for (final _ in _changes.stream) {
      yield Set<String>.from(_bookmarks[userId] ?? const <String>{});
    }
  }

  @override
  Future<void> toggleBookmark(String userId, String itemId) async {
    final set = _bookmarks.putIfAbsent(userId, () => <String>{});
    if (!set.remove(itemId)) {
      set.add(itemId);
    }
    _changes.add(null);
  }

  @override
  Stream<List<KeywordWatch>> watchesStream(String userId) async* {
    yield _forUser(userId);
    await for (final _ in _changes.stream) {
      yield _forUser(userId);
    }
  }

  List<KeywordWatch> _forUser(String userId) => _watches
      .where((w) => w.userId == userId)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<void> addWatch(String userId, String keyword) async {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) return;
    _watches.add(
      KeywordWatch(
        id: _uuid.v4(),
        userId: userId,
        keyword: trimmed,
        createdAt: DateTime.now(),
      ),
    );
    _changes.add(null);
  }

  @override
  Future<void> removeWatch(String watchId) async {
    _watches.removeWhere((w) => w.id == watchId);
    _changes.add(null);
  }
}
