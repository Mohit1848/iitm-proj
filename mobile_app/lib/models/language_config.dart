class LanguageConfig {
  static const List<String> supportedLanguages = [
    'en', 'hi', 'te', 'ta', 'mr', 'bn'
  ];

  static Map<String, String> languageNames = {
    'en': 'English',
    'hi': '[translate:हि न्दी] (Hindi)',
    'te': '[translate:తే లు గు] (Telugu)',
    'ta': '[translate:தமிழ்] (Tamil)',
    'mr': '[translate:मरा ठी] (Marathi)',
    'bn': '[translate:বাং লা] (Bengali)',
  };

  static String getLanguageName(String code) {
    return languageNames[code] ?? code;
  }

  static bool isSupported(String code) {
    return supportedLanguages.contains(code);
  }
}
