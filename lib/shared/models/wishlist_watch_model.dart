import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:warisan_kating/shared/models/item_model.dart';

/// A saved keyword alert for smart matching against newly uploaded items.
class KeywordWatch {
  final String id;
  final String userId;
  final String keyword;
  final DateTime createdAt;

  const KeywordWatch({
    required this.id,
    required this.userId,
    required this.keyword,
    required this.createdAt,
  });

  /// Returns true if [item] matches all whitespace-separated terms in [keyword].
  bool matchesItem(Item item) {
    final normalized = keyword.trim().toLowerCase();
    if (normalized.isEmpty) return false;

    final terms = normalized.split(RegExp(r'\s+'));
    final haystack =
        '${item.title} ${item.description} ${item.category} ${item.listingType}'
            .toLowerCase();
    return terms.every(haystack.contains);
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'keyword': keyword,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory KeywordWatch.fromMap(Map<String, dynamic> map) => KeywordWatch(
        id: map['id'] as String? ?? '',
        userId: map['userId'] as String? ?? '',
        keyword: map['keyword'] as String? ?? '',
        createdAt: map['createdAt'] is Timestamp
            ? (map['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
      );
}
