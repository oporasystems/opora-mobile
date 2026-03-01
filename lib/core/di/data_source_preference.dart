import 'package:shared_preferences/shared_preferences.dart';

import 'data_source_mode.dart';

/// Service for persisting and retrieving data source preference.
class DataSourcePreference {
  static const _key = 'data_source_mode';

  final SharedPreferences _prefs;

  DataSourcePreference(this._prefs);

  /// Get the current data source mode, defaults to mock.
  DataSourceMode get mode {
    final value = _prefs.getString(_key);
    if (value == 'real') return DataSourceMode.real;
    return DataSourceMode.mock;
  }

  /// Set the data source mode.
  Future<void> setMode(DataSourceMode mode) async {
    await _prefs.setString(_key, mode.name);
  }

  /// Check if using mock data.
  bool get isMock => mode == DataSourceMode.mock;
}
