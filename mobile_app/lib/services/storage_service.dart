import 'package:hive_flutter/hive_flutter.dart';
import '../models/field.dart';
import '../models/advisory.dart';

class StorageService {
  static const String fieldsBox = 'fields';
  static const String advisoriesBox = 'advisories';
  static const String settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    // Register adapters
    Hive.registerAdapter(FieldAdapter());
    Hive.registerAdapter(AdvisoryAdapter());
    // Open boxes
    await Hive.openBox<Field>(fieldsBox);
    await Hive.openBox<Advisory>(advisoriesBox);
    await Hive.openBox(settingsBox);
  }

  // Fields
  static Box<Field> get fields => Hive.box<Field>(fieldsBox);

  static Future<void> saveField(Field field) async {
    await fields.put(field.fieldId, field);
  }

  static List<Field> getAllFields() {
    return fields.values.toList();
  }

  static Field? getField(String fieldId) {
    return fields.get(fieldId);
  }

  // Advisories
  static Box<Advisory> get advisories => Hive.box<Advisory>(advisoriesBox);

  static Future<void> saveAdvisory(Advisory advisory) async {
    final key = '${advisory.fieldId}_${advisory.timestamp.millisecondsSinceEpoch}';
    await advisories.put(key, advisory);
  }

  static List<Advisory> getAdvisoriesForField(String fieldId) {
    return advisories.values
        .where((a) => a.fieldId == fieldId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  static List<Advisory> getAllAdvisories({int limit = 50}) {
    final all = advisories.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return all.take(limit).toList();
  }

  // Settings
  static Box get settings => Hive.box(settingsBox);

  static String getLanguage() {
    return settings.get('language', defaultValue: 'en') as String;
  }

  static Future<void> setLanguage(String lang) async {
    await settings.put('language', lang);
  }

  static bool getDemoMode() {
    return settings.get('demo_mode', defaultValue: true) as bool;
  }

  static Future<void> setDemoMode(bool enabled) async {
    await settings.put('demo_mode', enabled);
  }

  static bool getTTSEnabled() {
    return settings.get('tts_enabled', defaultValue: true) as bool;
  }

  static Future<void> setTTSEnabled(bool enabled) async {
    await settings.put('tts_enabled', enabled);
  }
}
