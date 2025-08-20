// lib/providers/locale_provider.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  Locale? _locale;

  Locale? get locale => _locale;

  LocaleProvider() {
    loadLocale();
  }

  Future<void> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString('app_lang') ?? 'en';
    _locale = Locale(_mapLangCode(langCode));
    notifyListeners();
  }

  Future<void> setLocale(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_lang', langCode);
    _locale = Locale(_mapLangCode(langCode));
    notifyListeners();
  }

  String _mapLangCode(String label) {
    switch (label) {
      case 'English':
        return 'en';
      case 'Marathi':
        return 'mr';
      default:
        return 'en';
    }
  }
}
