import 'package:equatable/equatable.dart';

import 'user.dart';
import 'user_role.dart';

/// Caregiver - person who receives notifications about the wearer.
class Caregiver extends Equatable {
  final User user;
  final String? wearerId;
  final String? relationship;

  const Caregiver({
    required this.user,
    this.wearerId,
    this.relationship,
  });

  String get id => user.id;
  String get email => user.email;
  String get name => user.name;
  String? get fcmToken => user.fcmToken;
  DateTime get createdAt => user.createdAt;

  bool get hasWearer => wearerId != null;

  Caregiver copyWith({
    User? user,
    String? wearerId,
    bool clearWearerId = false,
    String? relationship,
  }) {
    return Caregiver(
      user: user ?? this.user,
      wearerId: clearWearerId ? null : (wearerId ?? this.wearerId),
      relationship: relationship ?? this.relationship,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      ...user.toJson(),
      'wearerId': wearerId,
      'relationship': relationship,
    };
  }

  factory Caregiver.fromJson(Map<String, dynamic> json) {
    return Caregiver(
      user: User(
        id: json['id'] as String,
        email: json['email'] as String,
        name: json['name'] as String,
        role: UserRole.caregiver,
        fcmToken: json['fcmToken'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      ),
      wearerId: json['wearerId'] as String?,
      relationship: json['relationship'] as String?,
    );
  }

  @override
  List<Object?> get props => [user, wearerId, relationship];
}
