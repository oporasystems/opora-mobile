// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Opora';

  @override
  String get tabHome => 'Home';

  @override
  String get tabHistory => 'History';

  @override
  String get tabSettings => 'Settings';

  @override
  String get homeWelcome => 'Welcome to Opora';

  @override
  String get deviceConnected => 'Device connected';

  @override
  String get deviceDisconnected => 'Device disconnected';

  @override
  String batteryLevel(int level) {
    return 'Battery: $level%';
  }

  @override
  String lastSync(String time) {
    return 'Last sync: $time';
  }

  @override
  String get recentEvents => 'Recent events';

  @override
  String get noEvents => 'No events yet';

  @override
  String get allGood => 'All good';

  @override
  String get roleWearer => 'I wear the device';

  @override
  String get roleCaregiver => 'I\'m a caregiver';

  @override
  String get caregiver => 'Caregiver';

  @override
  String get wearer => 'Wearer';

  @override
  String get scanForDevices => 'Scan for devices';

  @override
  String get scanning => 'Scanning...';

  @override
  String get connecting => 'Connecting...';

  @override
  String get deviceAdded => 'Device added!';

  @override
  String get continueButton => 'Continue';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsTermsOfService => 'Terms of Service';

  @override
  String get settingsAnalytics => 'Analytics';

  @override
  String get settingsAnalyticsDescription =>
      'Help improve the app by sharing anonymous usage data';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsDevice => 'Device';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsConnectionLostAlert => 'Connection lost alerts';

  @override
  String get permissionsRequired => 'Bluetooth permissions required';

  @override
  String get permissionsDenied =>
      'Bluetooth permissions denied. Open settings?';

  @override
  String get openSettings => 'Settings';

  @override
  String get addYourDevice => 'Add your device';

  @override
  String get signalStrong => 'Signal: Strong';

  @override
  String get signalMedium => 'Signal: Medium';

  @override
  String get signalWeak => 'Signal: Weak';

  @override
  String get lowBattery => 'Low battery';

  @override
  String get connectDeviceHint =>
      'Connect your fall detection device to get started';

  @override
  String get fallDetected => 'Fall detected';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String hoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String daysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String get eventStatusNew => 'New';

  @override
  String get eventStatusAcknowledged => 'Acknowledged';

  @override
  String get eventStatusResolved => 'Resolved';

  @override
  String get viewAll => 'View all';

  @override
  String get noDevicePaired => 'No device paired';

  @override
  String get pairDevice => 'Pair device';

  @override
  String get firmware => 'Firmware';

  @override
  String pairedOn(String date) {
    return 'Paired on $date';
  }

  @override
  String lastSeen(String time) {
    return 'Last seen: $time';
  }

  @override
  String get unpairDevice => 'Unpair device';

  @override
  String get signOut => 'Sign out';

  @override
  String get setupTagline => 'Care and peace\nin every moment';

  @override
  String get setupConnectDevice => 'Connect device';

  @override
  String get setupAlreadyHaveAccount => 'Already have an account?';

  @override
  String get setupLoginLink => 'Login';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginHeading => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to your account';

  @override
  String get loginWithGoogle => 'Continue with Google';

  @override
  String get loginWithApple => 'Continue with Apple';

  @override
  String get inviteTitle => 'Accept Invite';

  @override
  String inviteWearerId(String id) {
    return 'Wearer ID: $id';
  }

  @override
  String inviteCode(String code) {
    return 'Invite code: $code';
  }

  @override
  String get inviteAccept => 'Accept & Connect';

  @override
  String get inviteNotFound => 'Invite not found or already used.';

  @override
  String get pairingTitle => 'Connect Device';

  @override
  String get pairingReady => 'Ready to scan';

  @override
  String get pairingRetry => 'Try again';

  @override
  String get pairingStop => 'Stop scanning';

  @override
  String get pairingBluetoothOff => 'Bluetooth is off';

  @override
  String get pairingBluetoothOffHint =>
      'Turn on Bluetooth in Settings to find nearby devices.';

  @override
  String get pairingPermissionHint =>
      'Bluetooth access is needed to find your device. Enable it in Settings.';

  @override
  String get pairingSearching => 'Looking for devices nearby…';

  @override
  String get pairingNoDevices =>
      'No devices found.\nMake sure your device is on and nearby.';

  @override
  String get pairingError => 'Connection error';

  @override
  String get pairingSuccess => 'Device connected!';

  @override
  String get createAccountHeading => 'Almost there!';

  @override
  String get createAccountSubtitle =>
      'Your device is paired and ready. Create an account to activate fall monitoring and keep your loved ones informed.';

  @override
  String get createAccountWearerHint =>
      'You\'ll wear the device and it will monitor your safety.';

  @override
  String get createAccountCaregiverHint =>
      'You\'ll receive alerts and monitor your loved one.';
}
