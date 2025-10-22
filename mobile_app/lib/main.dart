import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/storage_service.dart';
import 'services/ml_service.dart';
import 'services/translation_service.dart';
import 'services/tts_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    print('✓ Firebase initialized');
  } catch (e) {
    print('⚠ Firebase not configured: $e');
  }

  await StorageService.init();
  print('✓ Storage initialized');

  await MLService.init();
  print('✓ ML models initialized');

  await TTSService.init();
  print('✓ TTS initialized');

  await TranslationService.init();
  print('✓ Translation models ready');

  runApp(const PlantWhispererApp());
}
