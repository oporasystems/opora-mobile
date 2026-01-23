abstract class BleConstants {
  /// The FallDetector device advertises with this prefix.
  /// Example advertised names: "FallDetector(-48)", "FallDetector(-62)"
  static const String deviceNamePrefix = 'FallDetector';

  /// Scan duration before auto-stopping (seconds)
  static const int scanTimeoutSeconds = 15;

  /// Delay between reconnection attempts (seconds)
  static const int reconnectionDelaySeconds = 3;

  /// Maximum reconnection attempts before giving up
  static const int maxReconnectionAttempts = 5;

  /// Connection timeout (seconds)
  static const int connectionTimeoutSeconds = 10;
}
