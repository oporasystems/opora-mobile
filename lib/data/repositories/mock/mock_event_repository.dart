import '../../../domain/models/models.dart';
import '../../../domain/repositories/repositories.dart';
import 'mock_data_store.dart';

class MockEventRepository implements EventRepository {
  final MockDataStore _store;

  MockEventRepository({MockDataStore? store}) : _store = store ?? MockDataStore();

  @override
  Future<FallEvent?> getEvent(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.getEvent(id);
  }

  @override
  Future<List<FallEvent>> getEventsForWearer(
    String wearerId, {
    int? limit,
    DateTime? after,
  }) async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _store.getEventsForWearer(wearerId, limit: limit, after: after);
  }

  @override
  Future<List<FallEvent>> getNewEventsForWearer(String wearerId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.getNewEventsForWearer(wearerId);
  }

  @override
  Stream<List<FallEvent>> watchEventsForWearer(String wearerId, {int? limit}) {
    return _store.watchEventsForWearer(wearerId, limit: limit);
  }

  @override
  Stream<int> watchNewEventsCount(String wearerId) {
    return watchEventsForWearer(wearerId)
        .map((events) => events.where((e) => e.isNew).length);
  }

  @override
  Future<FallEvent> createEvent({
    required String wearerId,
    required DateTime timestamp,
    required double acceleration,
    double? latitude,
    double? longitude,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final event = FallEvent(
      id: _store.generateId(),
      wearerId: wearerId,
      timestamp: timestamp,
      acceleration: acceleration,
      latitude: latitude,
      longitude: longitude,
      status: EventStatus.newEvent,
    );

    _store.setEvent(event);
    return event;
  }

  @override
  Future<FallEvent> acknowledgeEvent({
    required String eventId,
    required String caregiverId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 150));

    final event = _store.getEvent(eventId);
    if (event == null) {
      throw Exception('Event not found');
    }

    final acknowledged = event.copyWith(
      status: EventStatus.acknowledged,
      acknowledgedAt: DateTime.now(),
      acknowledgedBy: caregiverId,
    );

    _store.setEvent(acknowledged);
    return acknowledged;
  }

  @override
  Future<FallEvent> resolveEvent(String eventId) async {
    await Future.delayed(const Duration(milliseconds: 150));

    final event = _store.getEvent(eventId);
    if (event == null) {
      throw Exception('Event not found');
    }

    final resolved = event.copyWith(
      status: EventStatus.resolved,
      resolvedAt: DateTime.now(),
    );

    _store.setEvent(resolved);
    return resolved;
  }
}
