import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n? of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n);
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('uk'),
  ];

  /// The application title
  ///
  /// In en, this message translates to:
  /// **'Opora'**
  String get appTitle;

  /// Home tab label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// History tab label
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// Settings tab label
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// Welcome message on home screen
  ///
  /// In en, this message translates to:
  /// **'Welcome to Opora'**
  String get homeWelcome;

  /// Status when device is connected
  ///
  /// In en, this message translates to:
  /// **'Device connected'**
  String get deviceConnected;

  /// Status when device is disconnected
  ///
  /// In en, this message translates to:
  /// **'Device disconnected'**
  String get deviceDisconnected;

  /// Battery level indicator
  ///
  /// In en, this message translates to:
  /// **'Battery: {level}%'**
  String batteryLevel(int level);

  /// Last synchronization time
  ///
  /// In en, this message translates to:
  /// **'Last sync: {time}'**
  String lastSync(String time);

  /// Recent events section title
  ///
  /// In en, this message translates to:
  /// **'Recent events'**
  String get recentEvents;

  /// Message when there are no events
  ///
  /// In en, this message translates to:
  /// **'No events yet'**
  String get noEvents;

  /// Status indicating everything is fine
  ///
  /// In en, this message translates to:
  /// **'All good'**
  String get allGood;

  /// Role selection for device wearer
  ///
  /// In en, this message translates to:
  /// **'I wear the device'**
  String get roleWearer;

  /// Role selection for caregiver
  ///
  /// In en, this message translates to:
  /// **'I\'m a caregiver'**
  String get roleCaregiver;

  /// Caregiver noun
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get caregiver;

  /// Device wearer noun
  ///
  /// In en, this message translates to:
  /// **'Wearer'**
  String get wearer;

  /// Button to start scanning for BLE devices
  ///
  /// In en, this message translates to:
  /// **'Scan for devices'**
  String get scanForDevices;

  /// Status while scanning for devices
  ///
  /// In en, this message translates to:
  /// **'Scanning...'**
  String get scanning;

  /// Status while connecting to device
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// Success message when device is paired
  ///
  /// In en, this message translates to:
  /// **'Device added!'**
  String get deviceAdded;

  /// Continue button label
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// Account settings section
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// Delete account option
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// Privacy policy link
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicy;

  /// Terms of service link
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get settingsTermsOfService;

  /// Analytics settings section
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get settingsAnalytics;

  /// Analytics toggle description
  ///
  /// In en, this message translates to:
  /// **'Help improve the app by sharing anonymous usage data'**
  String get settingsAnalyticsDescription;

  /// About section
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// App version
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// Device settings section
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get settingsDevice;

  /// Notifications settings section
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// Toggle for connection lost notifications
  ///
  /// In en, this message translates to:
  /// **'Connection lost alerts'**
  String get settingsConnectionLostAlert;

  /// Message when permissions are needed
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permissions required'**
  String get permissionsRequired;

  /// Message when permissions are permanently denied
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permissions denied. Open settings?'**
  String get permissionsDenied;

  /// Button to open app settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get openSettings;

  /// Title for device pairing screen
  ///
  /// In en, this message translates to:
  /// **'Add your device'**
  String get addYourDevice;

  /// Strong signal indicator
  ///
  /// In en, this message translates to:
  /// **'Signal: Strong'**
  String get signalStrong;

  /// Medium signal indicator
  ///
  /// In en, this message translates to:
  /// **'Signal: Medium'**
  String get signalMedium;

  /// Weak signal indicator
  ///
  /// In en, this message translates to:
  /// **'Signal: Weak'**
  String get signalWeak;

  /// Low battery warning
  ///
  /// In en, this message translates to:
  /// **'Low battery'**
  String get lowBattery;

  /// Hint when no device is connected
  ///
  /// In en, this message translates to:
  /// **'Connect your fall detection device to get started'**
  String get connectDeviceHint;

  /// Fall event title
  ///
  /// In en, this message translates to:
  /// **'Fall detected'**
  String get fallDetected;

  /// Time indicator for very recent
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// Time indicator for minutes ago
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String minutesAgo(int count);

  /// Time indicator for hours ago
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String hoursAgo(int count);

  /// Time indicator for days ago
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String daysAgo(int count);

  /// New event status
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get eventStatusNew;

  /// Acknowledged event status
  ///
  /// In en, this message translates to:
  /// **'Acknowledged'**
  String get eventStatusAcknowledged;

  /// Resolved event status
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get eventStatusResolved;

  /// View all link
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// Status when no device is paired
  ///
  /// In en, this message translates to:
  /// **'No device paired'**
  String get noDevicePaired;

  /// Button to pair a device
  ///
  /// In en, this message translates to:
  /// **'Pair device'**
  String get pairDevice;

  /// Firmware label
  ///
  /// In en, this message translates to:
  /// **'Firmware'**
  String get firmware;

  /// Paired date label
  ///
  /// In en, this message translates to:
  /// **'Paired on {date}'**
  String pairedOn(String date);

  /// Last seen time
  ///
  /// In en, this message translates to:
  /// **'Last seen: {time}'**
  String lastSeen(String time);

  /// Unpair device button
  ///
  /// In en, this message translates to:
  /// **'Unpair device'**
  String get unpairDevice;

  /// Sign out button
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// Welcome screen tagline
  ///
  /// In en, this message translates to:
  /// **'Care and peace\nin every moment'**
  String get setupTagline;

  /// CTA button on welcome screen
  ///
  /// In en, this message translates to:
  /// **'Connect device'**
  String get setupConnectDevice;

  /// Login prompt on welcome screen
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get setupAlreadyHaveAccount;

  /// Login link on welcome screen
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get setupLoginLink;

  /// Login screen app bar title
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// Login screen heading
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginHeading;

  /// Login screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get loginSubtitle;

  /// Google sign-in button
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get loginWithGoogle;

  /// Apple sign-in button
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get loginWithApple;

  /// Caregiver registration screen title
  ///
  /// In en, this message translates to:
  /// **'Accept Invite'**
  String get inviteTitle;

  /// Wearer ID label on invite screen
  ///
  /// In en, this message translates to:
  /// **'Wearer ID: {id}'**
  String inviteWearerId(String id);

  /// Invite code label
  ///
  /// In en, this message translates to:
  /// **'Invite code: {code}'**
  String inviteCode(String code);

  /// Accept invite button
  ///
  /// In en, this message translates to:
  /// **'Accept & Connect'**
  String get inviteAccept;

  /// Error when invite code is invalid
  ///
  /// In en, this message translates to:
  /// **'Invite not found or already used.'**
  String get inviteNotFound;

  /// Pairing screen app bar title
  ///
  /// In en, this message translates to:
  /// **'Connect Device'**
  String get pairingTitle;

  /// Status when BLE is ready but not yet scanning
  ///
  /// In en, this message translates to:
  /// **'Ready to scan'**
  String get pairingReady;

  /// Retry button on pairing error state
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get pairingRetry;

  /// Stop scanning button
  ///
  /// In en, this message translates to:
  /// **'Stop scanning'**
  String get pairingStop;

  /// Error title when Bluetooth is disabled
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off'**
  String get pairingBluetoothOff;

  /// Hint when Bluetooth is disabled
  ///
  /// In en, this message translates to:
  /// **'Turn on Bluetooth in Settings to find nearby devices.'**
  String get pairingBluetoothOffHint;

  /// Hint when Bluetooth permissions are denied
  ///
  /// In en, this message translates to:
  /// **'Bluetooth access is needed to find your device. Enable it in Settings.'**
  String get pairingPermissionHint;

  /// Placeholder while scanning with no results yet
  ///
  /// In en, this message translates to:
  /// **'Looking for devices nearby…'**
  String get pairingSearching;

  /// Placeholder when scan finished with no results
  ///
  /// In en, this message translates to:
  /// **'No devices found.\nMake sure your device is on and nearby.'**
  String get pairingNoDevices;

  /// Error title on BLE error state
  ///
  /// In en, this message translates to:
  /// **'Connection error'**
  String get pairingError;

  /// Success message after BLE connection
  ///
  /// In en, this message translates to:
  /// **'Device connected!'**
  String get pairingSuccess;

  /// Create account screen heading
  ///
  /// In en, this message translates to:
  /// **'Almost there!'**
  String get createAccountHeading;

  /// Create account screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Your device is paired and ready. Create an account to activate fall monitoring and keep your loved ones informed.'**
  String get createAccountSubtitle;

  /// Wearer role description on create account screen
  ///
  /// In en, this message translates to:
  /// **'You\'ll wear the device and it will monitor your safety.'**
  String get createAccountWearerHint;

  /// Caregiver role description on create account screen
  ///
  /// In en, this message translates to:
  /// **'You\'ll receive alerts and monitor your loved one.'**
  String get createAccountCaregiverHint;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'uk':
      return L10nUk();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
