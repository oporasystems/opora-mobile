enum UserRole {
  wearer,
  caregiver;

  String toJson() => name;

  static UserRole fromJson(String json) {
    return UserRole.values.firstWhere(
      (e) => e.name == json,
      orElse: () => UserRole.wearer,
    );
  }
}
