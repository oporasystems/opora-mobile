enum ConnectionStatus {
  pending,
  active,
  revoked;

  String toJson() => name;

  static ConnectionStatus fromJson(String json) {
    return ConnectionStatus.values.firstWhere(
      (e) => e.name == json,
      orElse: () => ConnectionStatus.pending,
    );
  }
}
