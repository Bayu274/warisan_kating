import 'dart:async';

import 'package:warisan_kating/services/barter_service.dart';
import 'package:warisan_kating/shared/models/barter_model.dart';

/// In-memory mock [BarterService] for tests and offline previews.
class MockBarterService implements BarterService {
  final List<Barter> _items = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Future<void> createRequest(Barter barter) async {
    _items.add(barter);
    _changes.add(null);
  }

  @override
  Stream<List<Barter>> incomingRequests(String ownerId) async* {
    yield _filter((b) => b.ownerId == ownerId);
    await for (final _ in _changes.stream) {
      yield _filter((b) => b.ownerId == ownerId);
    }
  }

  @override
  Stream<List<Barter>> outgoingRequests(String requesterId) async* {
    yield _filter((b) => b.requesterId == requesterId);
    await for (final _ in _changes.stream) {
      yield _filter((b) => b.requesterId == requesterId);
    }
  }

  List<Barter> _filter(bool Function(Barter) test) => _items
      .where(test)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<void> acceptRequest(String barterId) =>
      _setStatus(barterId, BarterStatus.accepted);

  @override
  Future<void> rejectRequest(String barterId) =>
      _setStatus(barterId, BarterStatus.rejected);

  @override
  Future<void> completeRequest(String barterId) =>
      _setStatus(barterId, BarterStatus.completed);

  Future<void> _setStatus(String barterId, BarterStatus status) async {
    final idx = _items.indexWhere((b) => b.id == barterId);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(status: status);
      _changes.add(null);
    }
  }
}
