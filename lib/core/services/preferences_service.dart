import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class PreferencesService {
  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  static Future<PreferencesService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  // Theme Mode
  ThemeMode getThemeMode() {
    final value = _prefs.getString(AppConstants.prefThemeMode);
    if (value == 'light') return ThemeMode.light;
    if (value == 'dark') return ThemeMode.dark;
    return ThemeMode.dark; // Default to Dark mode (DevOps theme)
  }

  Future<bool> setThemeMode(ThemeMode mode) async {
    String value;
    switch (mode) {
      case ThemeMode.light:
        value = 'light';
        break;
      case ThemeMode.dark:
        value = 'dark';
        break;
      case ThemeMode.system:
        value = 'system';
        break;
    }
    return _prefs.setString(AppConstants.prefThemeMode, value);
  }

  // Locale / Language
  Locale getLocale() {
    final langCode = _prefs.getString(AppConstants.prefLanguage) ?? 'en';
    return Locale(langCode);
  }

  Future<bool> setLocale(String langCode) async {
    return _prefs.setString(AppConstants.prefLanguage, langCode);
  }

  // Notification Toggles
  bool getNotifyOnFailures() {
    return _prefs.getBool(AppConstants.prefNotificationFailures) ?? true;
  }

  Future<bool> setNotifyOnFailures(bool value) async {
    return _prefs.setBool(AppConstants.prefNotificationFailures, value);
  }

  bool getNotifyOnDeployments() {
    return _prefs.getBool(AppConstants.prefNotificationDeployments) ?? true;
  }

  Future<bool> setNotifyOnDeployments(bool value) async {
    return _prefs.setBool(AppConstants.prefNotificationDeployments, value);
  }
}
