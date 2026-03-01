enum DeviceLogType {
  connected,
  disconnected,
  batteryLow;

  String toJson() {
    switch (this) {
      case DeviceLogType.connected:
        return 'connected';
      case DeviceLogType.disconnected:
        return 'disconnected';
      case DeviceLogType.batteryLow:
        return 'battery_low';
    }
  }

  static DeviceLogType fromJson(String json) {
    switch (json) {
      case 'connected':
        return DeviceLogType.connected;
      case 'disconnected':
        return DeviceLogType.disconnected;
      case 'battery_low':
        return DeviceLogType.batteryLow;
      default:
        return DeviceLogType.disconnected;
    }
  }
}
