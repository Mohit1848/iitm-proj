import 'package:flutter_tts/flutter_tts.dart';
import 'storage_service.dart';

class TTSService {
  static final FlutterTts _tts = FlutterTts();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    await _tts.setLanguage('en-IN');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _initialized = true;
  }

  static Future<void> setLanguage(String langCode) async {
    await init();
    final Map<String, String> langMap = {
      'en': 'en-IN',
      'hi': 'hi-IN',
      'te': 'te-IN',
      'ta': 'ta-IN',
      'mr': 'mr-IN',
      'bn': 'bn-IN',
    };
    final ttsLang = langMap[langCode] ?? 'en-IN';
    await _tts.setLanguage(ttsLang);
  }

  static Future<void> speak(String text) async {
    if (!StorageService.getTTSEnabled()) return;
    await init();
    await _tts.speak(text);
  }

  static Future<void> stop() async {
    await _tts.stop();
  }

  static Future<List<String>> getAvailableLanguages() async {
    await init();
    final languages = await _tts.getLanguages;
    return languages?.cast<String>() ?? [];
  }
}
