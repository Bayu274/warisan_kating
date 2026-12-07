import 'package:warisan_kating/shared/models/wishlist_watch_model.dart';

/// Contract for saved favorite items and smart keyword alerts.
abstract class WishlistService {
  Stream<Set<String>> bookmarkedIdsStream(String userId);
  Future<void> toggleBookmark(String userId, String itemId);

  Stream<List<KeywordWatch>> watchesStream(String userId);
  Future<void> addWatch(String userId, String keyword);
  Future<void> removeWatch(String watchId);
}
