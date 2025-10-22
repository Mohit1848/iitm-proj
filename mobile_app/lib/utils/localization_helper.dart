import 'package:flutter/material.dart';
import '../services/translation_service.dart';
import '../services/storage_service.dart';

class LocalizationHelper {
  /// Translate a single text to the current language
  static Future<String> translateText(String text) async {
    final currentLang = StorageService.getLanguage();
    if (currentLang == 'en') return text;
    return await TranslationService.translate(text, currentLang);
  }

  /// Translate a list of texts to the current language
  static Future<List<String>> translateList(List<String> texts) async {
    final currentLang = StorageService.getLanguage();
    if (currentLang == 'en') return texts;
    return await TranslationService.translateList(texts, currentLang);
  }

  /// Convert language code to Locale
  static Locale getLocaleFromCode(String code) {
    return Locale(code);
  }

  /// Extract language code from Locale
  static String getLanguageCodeFromLocale(Locale locale) {
    return locale.languageCode;
  }

  /// Get display name for language code
  static String getLanguageDisplayName(String code) {
    const Map<String, String> names = {
      'en': 'English',
      'hi': '[translate:हि न्दी ]',
      'te': '[translate:తె లు గు ]',
      'ta': '[translate:தமி ழ்]',
      'mr': '[translate:मरा ठी ]',
      'bn': '[translate:বাং লা]',
    };
    return names[code] ?? code.toUpperCase();
  }

  /// Check if RTL language
  static bool isRTL(String languageCode) {
    const rtlLanguages = ['ar', 'he', 'fa', 'ur'];
    return rtlLanguages.contains(languageCode);
  }

  /// Format date according to locale
  static String formatDate(DateTime date, String languageCode) {
    // Simplified - in production use intl package
    return '${date.day}/${date.month}/${date.year}';
  }

  /// Get appropriate number format
  static String formatNumber(double number, String languageCode) {
    return number.toStringAsFixed(2);
  }
}
