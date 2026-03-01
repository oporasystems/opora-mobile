import '../models/models.dart';

/// Event repository interface for managing fall events.
abstract class EventRepository {
  /// Get event by ID.
  Future<FallEvent?> getEvent(String id);

  /// Get events for wearer (ordered by timestamp desc).
  Future<List<FallEvent>> getEventsForWearer(
    String wearerId, {
    int? limit,
    DateTime? after,
  });

  /// Get new (unacknowledged) events for wearer.
  Future<List<FallEvent>> getNewEventsForWearer(String wearerId);

  /// Stream events for wearer.
  Stream<List<FallEvent>> watchEventsForWearer(
    String wearerId, {
    int? limit,
  });

  /// Stream new events count for wearer.
  Stream<int> watchNewEventsCount(String wearerId);

  /// Create a new fall event.
  Future<FallEvent> createEvent({
    required String wearerId,
    required DateTime timestamp,
    required double acceleration,
    double? latitude,
    double? longitude,
  });

  /// Acknowledge an event (mark as seen by caregiver).
  Future<FallEvent> acknowledgeEvent({
    required String eventId,
    required String caregiverId,
  });

  /// Resolve an event.
  Future<FallEvent> resolveEvent(String eventId);
}
