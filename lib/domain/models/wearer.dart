import 'package:equatable/equatable.dart';

import 'user.dart';
import 'user_role.dart';

/// Wearer - person who wears the fall detection device.
class Wearer extends Equatable {
  final User user;
  final int? age;
  final String? address;
  final String? medicalNotes;
  final String? deviceId;
  final String? caregiverId;

  const Wearer({
    required this.user,
    this.age,
    this.address,
    this.medicalNotes,
    this.deviceId,
    this.caregiverId,
  });

  String get id => user.id;
  String get email => user.email;
  String get name => user.name;
  String? get fcmToken => user.fcmToken;
  DateTime get createdAt => user.createdAt;

  bool get hasDevice => deviceId != null;
  bool get hasCaregiver => caregiverId != null;

  Wearer copyWith({
    User? user,
    int? age,
    String? address,
    String? medicalNotes,
    String? deviceId,
    bool clearDeviceId = false,
    String? caregiverId,
    bool clearCaregiverId = false,
  }) {
    return Wearer(
      user: user ?? this.user,
      age: age ?? this.age,
      address: address ?? this.address,
      medicalNotes: medicalNotes ?? this.medicalNotes,
      deviceId: clearDeviceId ? null : (deviceId ?? this.deviceId),
      caregiverId: clearCaregiverId ? null : (caregiverId ?? this.caregiverId),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      ...user.toJson(),
      'age': age,
      'address': address,
      'medicalNotes': medicalNotes,
      'deviceId': deviceId,
      'caregiverId': caregiverId,
    };
  }

  factory Wearer.fromJson(Map<String, dynamic> json) {
    return Wearer(
      user: User(
        id: json['id'] as String,
        email: json['email'] as String,
        name: json['name'] as String,
        role: UserRole.wearer,
        fcmToken: json['fcmToken'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      ),
      age: json['age'] as int?,
      address: json['address'] as String?,
      medicalNotes: json['medicalNotes'] as String?,
      deviceId: json['deviceId'] as String?,
      caregiverId: json['caregiverId'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        user,
        age,
        address,
        medicalNotes,
        deviceId,
        caregiverId,
      ];
}
