import 'dart:math';
import '../models/field.dart';
import '../models/advisory.dart';

class DemoDataGenerator {
  static final Random _random = Random();

  static List<Field> generateDemoFields() {
    return [
      Field(
        fieldId: 'field_1',
        name: 'Field A',
        crop: 'tomato',
        stage: 'mid',
        areaM2: 1000,
        lat: 19.07,
        lon: 72.88,
      ),
      Field(
        fieldId: 'field_2',
        name: 'Field B',
        crop: 'wheat',
        stage: 'development',
        areaM2: 1200,
        lat: 19.08,
        lon: 72.89,
      ),
      Field(
        fieldId: 'field_3',
        name: 'Field C',
        crop: 'rice',
        stage: 'late',
        areaM2: 900,
        lat: 19.06,
        lon: 72.87,
      ),
    ];
  }

  static Advisory generateDemoAdvisory(String fieldId) {
    final priorities = ['low', 'medium', 'high'];
    final priority = priorities[_random.nextInt(priorities.length)];
    final actions = <String>[];
    final reasons = <String>[];

    if (priority == 'high') {
      actions.add('⚠️ High disease risk detected. Inspect field immediately.');
      reasons.add('CNN detected late_blight with 87% confidence');
    } else if (priority == 'medium') {
      actions.add('💧 Irrigate field for 30 minutes (~300L).');
      reasons.add('ETc=5.2mm, Soil moisture=0.22, Deficit=0.03');
    } else {
      actions.add('✅ No immediate action required. Continue monitoring.');
      reasons.add('All parameters within normal range.');
    }

    return Advisory(
      fieldId: fieldId,
      timestamp: DateTime.now(),
      priority: priority,
      actions: actions,
      reasons: reasons,
      fusedScore: 0.65,
    );
  }

  static Map<String, dynamic> generateWeatherData() {
    return {
      'temp': 30 + _random.nextDouble() * 5,
      'humidity': 60 + _random.nextInt(20),
      'wind_speed': 2 + _random.nextDouble() * 3,
      'rain_forecast': _random.nextDouble() < 0.3 ? _random.nextDouble() * 10 : 0,
    };
  }

  static Map<String, dynamic> generateSoilData() {
    return {
      'moisture': 0.20 + _random.nextDouble() * 0.15,
      'pH': 6.5 + _random.nextDouble() * 1.0,
      'temperature': 22 + _random.nextDouble() * 8,
      'npk': {
        'N': 25 + _random.nextInt(15),
        'P': 10 + _random.nextInt(8),
        'K': 20 + _random.nextInt(10),
      },
    };
  }
}
