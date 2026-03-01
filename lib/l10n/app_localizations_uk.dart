// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class L10nUk extends L10n {
  L10nUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Опора';

  @override
  String get tabHome => 'Головна';

  @override
  String get tabHistory => 'Історія';

  @override
  String get tabSettings => 'Налаштування';

  @override
  String get homeWelcome => 'Ласкаво просимо до Опори';

  @override
  String get deviceConnected => 'Пристрій підключено';

  @override
  String get deviceDisconnected => 'Пристрій відключено';

  @override
  String batteryLevel(int level) {
    return 'Батарея: $level%';
  }

  @override
  String lastSync(String time) {
    return 'Остання синхронізація: $time';
  }

  @override
  String get recentEvents => 'Останні події';

  @override
  String get noEvents => 'Подій поки немає';

  @override
  String get allGood => 'Все добре';

  @override
  String get roleWearer => 'Я ношу пристрій';

  @override
  String get roleCaregiver => 'Я близька людина';

  @override
  String get caregiver => 'Близька людина';

  @override
  String get wearer => 'Користувач пристрою';

  @override
  String get scanForDevices => 'Шукати пристрої';

  @override
  String get scanning => 'Пошук...';

  @override
  String get connecting => 'Підключення...';

  @override
  String get deviceAdded => 'Пристрій додано!';

  @override
  String get continueButton => 'Продовжити';

  @override
  String get settingsAccount => 'Акаунт';

  @override
  String get settingsDeleteAccount => 'Видалити акаунт';

  @override
  String get settingsPrivacyPolicy => 'Політика конфіденційності';

  @override
  String get settingsTermsOfService => 'Умови використання';

  @override
  String get settingsAnalytics => 'Аналітика';

  @override
  String get settingsAnalyticsDescription =>
      'Допоможіть покращити додаток, надсилаючи анонімні дані використання';

  @override
  String get settingsAbout => 'Про додаток';

  @override
  String settingsVersion(String version) {
    return 'Версія $version';
  }

  @override
  String get settingsDevice => 'Пристрій';

  @override
  String get settingsNotifications => 'Сповіщення';

  @override
  String get settingsConnectionLostAlert => 'Сповіщення про втрату зв\'язку';

  @override
  String get permissionsRequired => 'Потрібен дозвіл на Bluetooth';

  @override
  String get permissionsDenied =>
      'Дозвіл на Bluetooth відхилено. Відкрити налаштування?';

  @override
  String get openSettings => 'Налаштування';

  @override
  String get addYourDevice => 'Додайте свій пристрій';

  @override
  String get signalStrong => 'Сигнал: Сильний';

  @override
  String get signalMedium => 'Сигнал: Середній';

  @override
  String get signalWeak => 'Сигнал: Слабкий';

  @override
  String get lowBattery => 'Низький заряд';

  @override
  String get connectDeviceHint =>
      'Підключіть пристрій для виявлення падінь, щоб почати';

  @override
  String get fallDetected => 'Виявлено падіння';

  @override
  String get justNow => 'Щойно';

  @override
  String minutesAgo(int count) {
    return '$count хв тому';
  }

  @override
  String hoursAgo(int count) {
    return '$count год тому';
  }

  @override
  String daysAgo(int count) {
    return '$count дн тому';
  }

  @override
  String get eventStatusNew => 'Нова';

  @override
  String get eventStatusAcknowledged => 'Переглянуто';

  @override
  String get eventStatusResolved => 'Вирішено';

  @override
  String get viewAll => 'Дивитись все';

  @override
  String get noDevicePaired => 'Пристрій не підключено';

  @override
  String get pairDevice => 'Підключити пристрій';

  @override
  String get firmware => 'Прошивка';

  @override
  String pairedOn(String date) {
    return 'Підключено $date';
  }

  @override
  String lastSeen(String time) {
    return 'Останній зв\'язок: $time';
  }

  @override
  String get unpairDevice => 'Відключити пристрій';

  @override
  String get signOut => 'Вийти';

  @override
  String get setupTagline => 'Турбота та спокій\nу кожен момент';

  @override
  String get setupConnectDevice => 'Приєднати пристрій';

  @override
  String get setupAlreadyHaveAccount => 'Вже є акаунт?';

  @override
  String get setupLoginLink => 'Логін';

  @override
  String get loginTitle => 'Увійти';

  @override
  String get loginHeading => 'З поверненням';

  @override
  String get loginSubtitle => 'Увійдіть у свій акаунт';

  @override
  String get loginWithGoogle => 'Продовжити з Google';

  @override
  String get loginWithApple => 'Продовжити з Apple';

  @override
  String get inviteTitle => 'Прийняти запрошення';

  @override
  String inviteWearerId(String id) {
    return 'ID користувача: $id';
  }

  @override
  String inviteCode(String code) {
    return 'Код запрошення: $code';
  }

  @override
  String get inviteAccept => 'Прийняти та підключитися';

  @override
  String get inviteNotFound => 'Запрошення не знайдено або вже використано.';

  @override
  String get pairingTitle => 'Підключити пристрій';

  @override
  String get pairingReady => 'Готово до пошуку';

  @override
  String get pairingRetry => 'Спробувати знову';

  @override
  String get pairingStop => 'Зупинити пошук';

  @override
  String get pairingBluetoothOff => 'Bluetooth вимкнено';

  @override
  String get pairingBluetoothOffHint =>
      'Увімкніть Bluetooth у налаштуваннях, щоб знайти пристрої поруч.';

  @override
  String get pairingPermissionHint =>
      'Для пошуку пристрою потрібен доступ до Bluetooth. Увімкніть його у налаштуваннях.';

  @override
  String get pairingSearching => 'Шукаємо пристрої поруч…';

  @override
  String get pairingNoDevices =>
      'Пристроїв не знайдено.\nПереконайтесь, що пристрій увімкнено і знаходиться поруч.';

  @override
  String get pairingError => 'Помилка підключення';

  @override
  String get pairingSuccess => 'Пристрій підключено!';

  @override
  String get createAccountHeading => 'Майже готово!';

  @override
  String get createAccountSubtitle =>
      'Пристрій підключено та готовий до роботи. Створіть акаунт, щоб активувати моніторинг падінь і тримати близьких в курсі.';

  @override
  String get createAccountWearerHint =>
      'Ви будете носити пристрій, який стежитиме за вашою безпекою.';

  @override
  String get createAccountCaregiverHint =>
      'Ви отримуватимете сповіщення та стежитимете за близькою людиною.';
}
