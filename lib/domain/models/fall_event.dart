import 'package:equatable/equatable.dart';

import 'event_status.dart';

/// Fall event detected by the device.
class FallEvent extends Equatable {
  final String id;
  final String wearerId;
  final DateTime timestamp;
  final double acceleration;
  final double? latitude;
  final double? longitude;
  final EventStatus status;
  final DateTime? acknowledgedAt;
  final DateTime? resolvedAt;
  final String? acknowledgedBy;

  const FallEvent({
    required this.id,
    required this.wearerId,
    required this.timestamp,
    required this.acceleration,
    this.latitude,
    this.longitude,
    required this.status,
    this.acknowledgedAt,
    this.resolvedAt,
    this.acknowledgedBy,
  });

  bool get isNew => status == EventStatus.newEvent;
  bool get isAcknowledged => status == EventStatus.acknowledged;
  bool get isResolved => status == EventStatus.resolved;
  bool get hasLocation => latitude != null && longitude != null;

  FallEvent copyWith({
    String? id,
    String? wearerId,
    DateTime? timestamp,
    double? acceleration,
    double? latitude,
    double? longitude,
    EventStatus? status,
    DateTime? acknowledgedAt,
    DateTime? resolvedAt,
    String? acknowledgedBy,
  }) {
    return FallEvent(
      id: id ?? this.id,
      wearerId: wearerId ?? this.wearerId,
      timestamp: timestamp ?? this.timestamp,
      acceleration: acceleration ?? this.acceleration,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      status: status ?? this.status,
      acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      acknowledgedBy: acknowledgedBy ?? this.acknowledgedBy,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'wearerId': wearerId,
      'timestamp': timestamp.toIso8601String(),
      'acceleration': acceleration,
      'latitude': latitude,
      'longitude': longitude,
      'status': status.toJson(),
      'acknowledgedAt': acknowledgedAt?.toIso8601String(),
      'resolvedAt': resolvedAt?.toIso8601String(),
      'acknowledgedBy': acknowledgedBy,
    };
  }

  factory FallEvent.fromJson(Map<String, dynamic> json) {
    return FallEvent(
      id: json['id'] as String,
      wearerId: json['wearerId'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      acceleration: (json['acceleration'] as num).toDouble(),
      latitude: json['latitude'] as double?,
      longitude: json['longitude'] as double?,
      status: EventStatus.fromJson(json['status'] as String),
      acknowledgedAt: json['acknowledgedAt'] != null
          ? DateTime.parse(json['acknowledgedAt'] as String)
          : null,
      resolvedAt: json['resolvedAt'] != null
          ? DateTime.parse(json['resolvedAt'] as String)
          : null,
      acknowledgedBy: json['acknowledgedBy'] as String?,
    );
  }

  /// Parse from device ASCII format: {"t": "FALL", "ts": "...", "a": 2.19}
  factory FallEvent.fromDevicePayload({
    required String id,
    required String wearerId,
    required Map<String, dynamic> payload,
    double? latitude,
    double? longitude,
  }) {
    return FallEvent(
      id: id,
      wearerId: wearerId,
      timestamp: DateTime.parse(payload['ts'] as String),
      acceleration: (payload['a'] as num).toDouble(),
      latitude: latitude,
      longitude: longitude,
      status: EventStatus.newEvent,
    );
  }

  @override
  List<Object?> get props => [
        id,
        wearerId,
        timestamp,
        acceleration,
        latitude,
        longitude,
        status,
        acknowledgedAt,
        resolvedAt,
        acknowledgedBy,
      ];
}
