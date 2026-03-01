import 'package:equatable/equatable.dart';

import 'connection_status.dart';

/// Connection between a wearer and a caregiver.
class Connection extends Equatable {
  final String id;
  final String wearerId;
  final String? caregiverId;
  final ConnectionStatus status;
  final String inviteCode;
  final DateTime createdAt;
  final DateTime? activatedAt;

  const Connection({
    required this.id,
    required this.wearerId,
    this.caregiverId,
    required this.status,
    required this.inviteCode,
    required this.createdAt,
    this.activatedAt,
  });

  bool get isPending => status == ConnectionStatus.pending;
  bool get isActive => status == ConnectionStatus.active;
  bool get isRevoked => status == ConnectionStatus.revoked;

  Connection copyWith({
    String? id,
    String? wearerId,
    String? caregiverId,
    ConnectionStatus? status,
    String? inviteCode,
    DateTime? createdAt,
    DateTime? activatedAt,
  }) {
    return Connection(
      id: id ?? this.id,
      wearerId: wearerId ?? this.wearerId,
      caregiverId: caregiverId ?? this.caregiverId,
      status: status ?? this.status,
      inviteCode: inviteCode ?? this.inviteCode,
      createdAt: createdAt ?? this.createdAt,
      activatedAt: activatedAt ?? this.activatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'wearerId': wearerId,
      'caregiverId': caregiverId,
      'status': status.toJson(),
      'inviteCode': inviteCode,
      'createdAt': createdAt.toIso8601String(),
      'activatedAt': activatedAt?.toIso8601String(),
    };
  }

  factory Connection.fromJson(Map<String, dynamic> json) {
    return Connection(
      id: json['id'] as String,
      wearerId: json['wearerId'] as String,
      caregiverId: json['caregiverId'] as String?,
      status: ConnectionStatus.fromJson(json['status'] as String),
      inviteCode: json['inviteCode'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      activatedAt: json['activatedAt'] != null
          ? DateTime.parse(json['activatedAt'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        wearerId,
        caregiverId,
        status,
        inviteCode,
        createdAt,
        activatedAt,
      ];
}
