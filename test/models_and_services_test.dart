import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warisan_kating/core/utils/formatters.dart';
import 'package:warisan_kating/services/mock/mock_auth_service.dart';
import 'package:warisan_kating/services/mock/mock_barter_service.dart';
import 'package:warisan_kating/services/mock/mock_chat_service.dart';
import 'package:warisan_kating/services/mock/mock_wishlist_service.dart';
import 'package:warisan_kating/shared/models/barter_model.dart';
import 'package:warisan_kating/shared/models/chat_message_model.dart';
import 'package:warisan_kating/shared/models/item_model.dart';
import 'package:warisan_kating/shared/models/user_model.dart';
import 'package:warisan_kating/shared/models/wishlist_watch_model.dart';

void main() {
  group('Models', () {
    test('Item serializes and deserializes with listingType and defaults', () {
      final now = DateTime(2026, 12, 1, 10, 30);
      final item = Item(
        id: 'i-1',
        title: 'Jas Lab Kimia',
        description: 'Ukuran L bersih',
        price: 0,
        condition: 'Bekas - Layak',
        category: 'Pakaian',
        listingType: 'Pinjam',
        imageUrl: 'https://example.com/jas.jpg',
        sellerId: 'u-1',
        timestamp: now,
      );

      final roundTrip = Item.fromMap(item.toMap());
      expect(roundTrip.id, 'i-1');
      expect(roundTrip.listingType, 'Pinjam');
      expect(roundTrip.category, 'Pakaian');
      expect(roundTrip.timestamp, now);

      // Legacy document without listingType infers Barter when price == 0
      final legacy = Item.fromMap({
        'id': 'i-2',
        'title': 'Diktat',
        'description': 'Catatan',
        'price': 0,
        'condition': 'Baru',
        'imageUrl': '',
        'sellerId': 'u-2',
        'timestamp': Timestamp.fromDate(now),
      });
      expect(legacy.listingType, 'Barter');
    });

    test('User serialization supports optional profile fields', () {
      const user = User(
        id: 'u-1',
        name: 'Dhafin',
        contact: '081234',
        email: 'dhafin@student.uns.ac.id',
        studyProgram: 'Informatika',
        photoUrl: 'https://example.com/a.jpg',
      );
      final parsed = User.fromMap(user.toMap());
      expect(parsed.studyProgram, 'Informatika');
      expect(parsed.email, 'dhafin@student.uns.ac.id');
      expect(parsed.photoUrl, 'https://example.com/a.jpg');
    });

    test('KeywordWatch matches multi-term queries case-insensitively', () {
      final watch = KeywordWatch(
        id: 'w-1',
        userId: 'u-1',
        keyword: 'jas lab',
        createdAt: DateTime.now(),
      );
      final matching = Item(
        id: '1',
        title: 'Jas Laboratorium Ukuran L',
        description: 'Masih bagus',
        price: 35000,
        condition: 'Bekas - Layak',
        category: 'Pakaian',
        imageUrl: '',
        sellerId: 'u-2',
        timestamp: DateTime.now(),
      );
      final other = matching.copyWith(title: 'Buku Kalkulus');

      expect(watch.matchesItem(matching), isTrue);
      expect(watch.matchesItem(other), isFalse);
    });
  });

  group('Mock Services', () {
    test('MockAuthService handles signUp, signIn, and signOut', () async {
      final auth = MockAuthService();
      expect(auth.currentUser, isNull);

      final user = await auth.signUpWithEmail(
        name: 'Faiz',
        email: 'faiz@student.uns.ac.id',
        password: 'password123',
        studyProgram: 'Informatika',
      );
      expect(auth.currentUser?.id, user.id);

      await auth.signOut();
      expect(auth.currentUser, isNull);

      final signedIn = await auth.signInWithEmail(
        email: 'faiz@student.uns.ac.id',
        password: 'password123',
      );
      expect(signedIn.name, 'Faiz');
    });

    test('MockWishlistService toggles bookmarks and keyword watches', () async {
      final wishlist = MockWishlistService();

      await wishlist.toggleBookmark('u-1', 'item-1');
      expect(await wishlist.bookmarkedIdsStream('u-1').first, {'item-1'});

      await wishlist.toggleBookmark('u-1', 'item-1');
      expect(await wishlist.bookmarkedIdsStream('u-1').first, isEmpty);

      await wishlist.addWatch('u-1', 'Arduino Uno');
      final watches = await wishlist.watchesStream('u-1').first;
      expect(watches.length, 1);
      expect(watches.first.keyword, 'Arduino Uno');

      await wishlist.removeWatch(watches.first.id);
      expect(await wishlist.watchesStream('u-1').first, isEmpty);
    });

    test('MockBarterService updates status lifecycle', () async {
      final barterService = MockBarterService();
      final barter = Barter(
        id: 'b-1',
        itemId: 'item-1',
        offerItemId: '',
        requesterId: 'buyer-1',
        ownerId: 'seller-1',
        message: 'Tukar dengan buku Aljabar?',
        status: BarterStatus.pending,
        createdAt: DateTime.now(),
      );

      await barterService.createRequest(barter);
      expect(
        (await barterService.incomingRequests('seller-1').first).first.status,
        BarterStatus.pending,
      );

      await barterService.acceptRequest('b-1');
      expect(
        (await barterService.incomingRequests('seller-1').first).first.status,
        BarterStatus.accepted,
      );

      await barterService.completeRequest('b-1');
      expect(
        (await barterService.outgoingRequests('buyer-1').first).first.status,
        BarterStatus.completed,
      );
    });

    test('MockChatService reuses rooms and emits sent messages', () async {
      final chat = MockChatService();
      final r1 = await chat.getOrCreateRoom(
        userId: 'u-1',
        peerId: 'u-2',
        itemId: 'item-1',
      );
      final r2 = await chat.getOrCreateRoom(
        userId: 'u-1',
        peerId: 'u-2',
        itemId: 'item-1',
      );
      expect(r1.id, r2.id);

      await chat.sendMessage(
        r1.id,
        ChatMessage(
          id: '',
          senderId: 'u-1',
          receiverId: 'u-2',
          text: 'Masih ada kak?',
          timestamp: DateTime.now(),
        ),
      );
      final messages = await chat.messagesStream(r1.id).first;
      expect(messages.length, 1);
      expect(messages.first.text, 'Masih ada kak?');
    });
  });

  group('Formatters', () {
    test('formatRupiah formats Indonesian thousands and free/barter labels', () {
      expect(formatRupiah(75000), 'Rp 75.000');
      expect(formatRupiah(1500000), 'Rp 1.500.000');
      expect(formatRupiah(0, listingType: 'Gratis'), 'Gratis');
      expect(formatRupiah(0), 'Barter / Gratis');
    });

    test('formatRelativeTime formats minutes, hours, and fallback dates', () {
      final now = DateTime(2026, 12, 7, 15, 0);
      expect(formatRelativeTime(now, now: now), 'Baru saja');
      expect(
        formatRelativeTime(now.subtract(const Duration(minutes: 12)), now: now),
        '12 mnt lalu',
      );
      expect(
        formatRelativeTime(now.subtract(const Duration(hours: 3)), now: now),
        '3 jam lalu',
      );
      expect(
        formatRelativeTime(DateTime(2026, 11, 1, 10, 0), now: now),
        '1/11/2026',
      );
    });
  });
}
