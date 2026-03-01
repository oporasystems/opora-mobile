import 'package:equatable/equatable.dart';

import 'device_log_type.dart';

/// Log entry for device connection events.
class DeviceLog extends Equatable {
  final String id;
  final String deviceId;
  final String wearerId;
  final DeviceLogType type;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  const DeviceLog({
    required this.id,
    required this.deviceId,
    required this.wearerId,
    required this.type,
    required this.timestamp,
    this.metadata,
  });

  DeviceLog copyWith({
    String? id,
    String? deviceId,
    String? wearerId,
    DeviceLogType? type,
    DateTime? timestamp,
    Map<String, dynamic>? metadata,
  }) {
    return DeviceLog(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      wearerId: wearerId ?? this.wearerId,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'deviceId': deviceId,
      'wearerId': wearerId,
      'type': type.toJson(),
      'timestamp': timestamp.toIso8601String(),
      'metadata': metadata,
    };
  }

  factory DeviceLog.fromJson(Map<String, dynamic> json) {
    return DeviceLog(
      id: json['id'] as String,
      deviceId: json['deviceId'] as String,
      wearerId: json['wearerId'] as String,
      type: DeviceLogType.fromJson(json['type'] as String),
      timestamp: DateTime.parse(json['timestamp'] as String),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        deviceId,
        wearerId,
        type,
        timestamp,
        metadata,
      ];
}
