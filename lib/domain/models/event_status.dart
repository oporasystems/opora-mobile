enum EventStatus {
  /// New event, not yet seen by caregiver
  newEvent,

  /// Caregiver has acknowledged the event
  acknowledged,

  /// Event has been resolved
  resolved;

  String toJson() {
    switch (this) {
      case EventStatus.newEvent:
        return 'new';
      case EventStatus.acknowledged:
        return 'acknowledged';
      case EventStatus.resolved:
        return 'resolved';
    }
  }

  static EventStatus fromJson(String json) {
    switch (json) {
      case 'new':
        return EventStatus.newEvent;
      case 'acknowledged':
        return EventStatus.acknowledged;
      case 'resolved':
        return EventStatus.resolved;
      default:
        return EventStatus.newEvent;
    }
  }
}
