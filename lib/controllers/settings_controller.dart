import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends ChangeNotifier {
  final SharedPreferences _prefs;

  Locale _locale;
  ThemeMode _themeMode;
  bool _notificationsEnabled;
  bool _whatsAppRemindersEnabled;

  SettingsController(this._prefs)
      : _locale = Locale(_prefs.getString('locale') ?? 'en'),
        _themeMode = _prefs.getBool('darkMode') == true
            ? ThemeMode.dark
            : ThemeMode.light,
        _notificationsEnabled = _prefs.getBool('notificationsEnabled') ?? true,
        _whatsAppRemindersEnabled =
            _prefs.getBool('whatsAppRemindersEnabled') ?? true;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get isUrdu => _locale.languageCode == 'ur';
  bool get isDark => _themeMode == ThemeMode.dark;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get whatsAppRemindersEnabled => _whatsAppRemindersEnabled;

  Future<void> setLocale(String languageCode) async {
    _locale = Locale(languageCode);
    await _prefs.setString('locale', languageCode);
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await _prefs.setBool('darkMode', _themeMode == ThemeMode.dark);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    await _prefs.setBool('notificationsEnabled', value);
    notifyListeners();
  }

  Future<void> setWhatsAppRemindersEnabled(bool value) async {
    _whatsAppRemindersEnabled = value;
    await _prefs.setBool('whatsAppRemindersEnabled', value);
    notifyListeners();
  }
}
