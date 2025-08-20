// lib/providers/app_settings_provider.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;
  String _chatLanguage = "Mix"; // 🔥 NEW: reactive chat language

  AppSettingsProvider() {
    _loadPreferences();
  }

  // ✅ Getters
  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;
  String get chatLanguage => _chatLanguage;

  /// 🌙 Toggle between light and dark
  void toggleTheme(bool isDarkMode) {
    final newMode = isDarkMode ? ThemeMode.dark : ThemeMode.light;
    if (newMode != _themeMode) {
      _themeMode = newMode;
      _saveThemeMode();
      notifyListeners();
    }
  }

  /// 🌐 Set app locale (e.g. "en", "mr")
  void setLocale(String languageCode) async {
    _locale = Locale(languageCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', languageCode);
    await prefs.setString('app_lang', languageCode == "en" ? "English" : "Marathi"); // keep them in sync
    notifyListeners();
  }

  /// 🌐 Clear locale to follow system default
  void clearLocale() {
    _locale = null;
    _saveLocale();
    notifyListeners();
  }

  /// 🗣️ Set GPT Chat Language (e.g. English, Marathi, Mix)
  Future<void> setChatLanguage(String lang) async {
    _chatLanguage = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("chat_lang", lang);
    notifyListeners();
  }

  /// 🚀 Load from SharedPreferences
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    // Theme
    final modeStr = prefs.getString('themeMode');
    if (modeStr != null) {
      _themeMode = ThemeMode.values.firstWhere(
            (e) => e.toString() == modeStr,
        orElse: () => ThemeMode.system,
      );
    }

    // Locale
    final langCode = prefs.getString('locale');
    if (langCode != null) {
      _locale = Locale(langCode);
    }

    // Chat Language
    _chatLanguage = prefs.getString('chat_lang') ?? "Mix";

    notifyListeners();
  }

  Future<void> _saveThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', _themeMode.toString());
  }

  Future<void> _saveLocale() async {
    final prefs = await SharedPreferences.getInstance();
    if (_locale != null) {
      await prefs.setString('locale', _locale!.languageCode);
    } else {
      await prefs.remove('locale');
    }
  }

  void toggle() {
    toggleTheme(_themeMode != ThemeMode.dark);
  }
}
