import 'dart:async';

import 'package:uuid/uuid.dart';
import 'package:warisan_kating/services/chat_service.dart';
import 'package:warisan_kating/shared/models/chat_message_model.dart';
import 'package:warisan_kating/shared/models/chat_room_model.dart';

/// In-memory mock for chat operations.
class MockChatService implements ChatService {
  static const _uuid = Uuid();

  final Map<String, ChatRoom> _rooms = {};
  final Map<String, List<ChatMessage>> _messages = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Future<ChatRoom> getOrCreateRoom({
    required String userId,
    required String peerId,
    required String itemId,
  }) async {
    for (final room in _rooms.values) {
      if (room.itemId == itemId &&
          room.participants.contains(userId) &&
          room.participants.contains(peerId)) {
        return room;
      }
    }
    final room = ChatRoom(
      id: _uuid.v4(),
      itemId: itemId,
      participants: [userId, peerId],
      lastMessage: '',
      updatedAt: DateTime.now(),
    );
    _rooms[room.id] = room;
    _changes.add(null);
    return room;
  }

  @override
  Stream<List<ChatRoom>> roomsStream(String userId) async* {
    yield _roomsFor(userId);
    await for (final _ in _changes.stream) {
      yield _roomsFor(userId);
    }
  }

  List<ChatRoom> _roomsFor(String userId) => _rooms.values
      .where((r) => r.participants.contains(userId))
      .toList()
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  @override
  Stream<List<ChatMessage>> messagesStream(String chatId) async* {
    yield List.unmodifiable(_messages[chatId] ?? const []);
    await for (final _ in _changes.stream) {
      yield List.unmodifiable(_messages[chatId] ?? const []);
    }
  }

  @override
  Future<void> sendMessage(String chatId, ChatMessage message) async {
    _messages.putIfAbsent(chatId, () => []);
    final saved = message.copyWith(
      id: message.id.isEmpty ? _uuid.v4() : message.id,
    );
    _messages[chatId]!.add(saved);
    final room = _rooms[chatId];
    if (room != null) {
      _rooms[chatId] = room.copyWith(
        lastMessage: saved.text,
        updatedAt: saved.timestamp,
      );
    }
    _changes.add(null);
  }
}
