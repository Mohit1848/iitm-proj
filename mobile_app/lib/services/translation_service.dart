import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class TranslationService {
  static final Map<String, OnDeviceTranslator> _translators = {};
  static final OnDeviceTranslatorModelManager _modelManager = OnDeviceTranslatorModelManager();

  static Future<void> init() async {
    final langs = ['hi', 'te', 'ta', 'mr', 'bn'];
    for (final lang in langs) {
      try {
        final targetLang = _getTranslateLanguage(lang);
        final isDownloaded = await _modelManager.isModelDownloaded(targetLang.bcpCode);
        if (!isDownloaded) {
          print('Downloading translation model for $lang...');
          await _modelManager.downloadModel(targetLang.bcpCode);
        }
      } catch (e) {
        print('Failed to download model for $lang: $e');
      }
    }
  }

  static TranslateLanguage _getTranslateLanguage(String code) {
    switch (code) {
      case 'hi':
        return TranslateLanguage.hindi;
      case 'te':
        return TranslateLanguage.telugu;
      case 'ta':
        return TranslateLanguage.tamil;
      case 'mr':
        return TranslateLanguage.marathi;
      case 'bn':
        return TranslateLanguage.bengali;
      default:
        return TranslateLanguage.english;
    }
  }

  static Future<String> translate(String text, String targetLang) async {
    if (targetLang == 'en') return text;
    try {
      final key = 'en-$targetLang';
      if (!_translators.containsKey(key)) {
        _translators[key] = OnDeviceTranslator(
          sourceLanguage: TranslateLanguage.english,
          targetLanguage: _getTranslateLanguage(targetLang),
        );
      }
      final translator = _translators[key]!;
      final translated = await translator.translateText(text);
      return translated;
    } catch (e) {
      print('Translation error: $e');
      return text;
    }
  }

  static Future<List<String>> translateList(List<String> texts, String targetLang) async {
    return Future.wait(texts.map((text) => translate(text, targetLang)));
  }

  static Future<void> dispose() async {
    for (final translator in _translators.values) {
      translator.close();
    }
    _translators.clear();
  }
}
