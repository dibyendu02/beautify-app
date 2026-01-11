import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageService {
  static const String _languageKey = 'selected_language';
  static const String _defaultLanguage = 'en';

  static Future<String> getSelectedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey) ?? _defaultLanguage;
  }

  static Future<void> setSelectedLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }

  static List<Map<String, String>> getSupportedLanguages() {
    return [
      {'code': 'en', 'name': 'English', 'nativeName': 'English'},
      {'code': 'et', 'name': 'Estonian', 'nativeName': 'Eesti'},
    ];
  }

  static String getLanguageName(String languageCode) {
    final languages = getSupportedLanguages();
    final language = languages.firstWhere(
      (lang) => lang['code'] == languageCode,
      orElse: () => languages.first,
    );
    return language['nativeName'] ?? 'English';
  }
}

// Language state notifier
class LanguageNotifier extends StateNotifier<Locale> {
  LanguageNotifier() : super(const Locale('en')) {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final languageCode = await LanguageService.getSelectedLanguage();
    state = Locale(languageCode);
  }

  Future<void> changeLanguage(String languageCode) async {
    await LanguageService.setSelectedLanguage(languageCode);
    state = Locale(languageCode);
  }
}

// Provider for language state
final languageProvider = StateNotifierProvider<LanguageNotifier, Locale>(
  (ref) => LanguageNotifier(),
);