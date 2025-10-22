import 'dart:io';
import 'package:tflite_flutter/tflite_flutter.dart';

class MLService {
  static Interpreter? _diseaseModel;
  static Interpreter? _acousticModel;

  static Future<void> init() async {
    try {
      _diseaseModel = await Interpreter.fromAsset(
        'assets/models/disease_detector.tflite',
      );
      print('Disease model loaded: ${_diseaseModel?.getInputTensors()}');

      try {
        _acousticModel = await Interpreter.fromAsset(
          'assets/models/acoustic_stress.tflite',
        );
        print('Acoustic model loaded');
      } catch (e) {
        print('Acoustic model not available: $e');
      }
    } catch (e) {
      print('ML models not loaded: $e');
    }
  }

  static Future<Map<String, dynamic>> predictDisease(String imagePath) async {
    // In real implementation: load and preprocess image, run through model
    // Demo fallback
    return {
      'disease_prob': 0.35,
      'disease_type': 'healthy',
      'confidence': 0.85,
    };
  }

  static Future<Map<String, dynamic>> predictAcousticStress(String? audioPath) async {
    // Demo fallback
    return {
      'stress_prob': 0.25,
      'confidence': 0.70,
    };
  }

  static void dispose() {
    _diseaseModel?.close();
    _acousticModel?.close();
  }
}
