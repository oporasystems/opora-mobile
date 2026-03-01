import 'package:equatable/equatable.dart';

/// Fall detection device.
class Device extends Equatable {
  final String id;
  final String name;
  final int batteryLevel;
  final String? firmwareVersion;
  final DateTime lastSeen;
  final DateTime pairedAt;
  final String wearerId;

  const Device({
    required this.id,
    required this.name,
    required this.batteryLevel,
    this.firmwareVersion,
    required this.lastSeen,
    required this.pairedAt,
    required this.wearerId,
  });

  bool get isLowBattery => batteryLevel < 20;

  Device copyWith({
    String? id,
    String? name,
    int? batteryLevel,
    String? firmwareVersion,
    DateTime? lastSeen,
    DateTime? pairedAt,
    String? wearerId,
  }) {
    return Device(
      id: id ?? this.id,
      name: name ?? this.name,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
      lastSeen: lastSeen ?? this.lastSeen,
      pairedAt: pairedAt ?? this.pairedAt,
      wearerId: wearerId ?? this.wearerId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'batteryLevel': batteryLevel,
      'firmwareVersion': firmwareVersion,
      'lastSeen': lastSeen.toIso8601String(),
      'pairedAt': pairedAt.toIso8601String(),
      'wearerId': wearerId,
    };
  }

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: json['id'] as String,
      name: json['name'] as String,
      batteryLevel: json['batteryLevel'] as int,
      firmwareVersion: json['firmwareVersion'] as String?,
      lastSeen: DateTime.parse(json['lastSeen'] as String),
      pairedAt: DateTime.parse(json['pairedAt'] as String),
      wearerId: json['wearerId'] as String,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        batteryLevel,
        firmwareVersion,
        lastSeen,
        pairedAt,
        wearerId,
      ];
}
