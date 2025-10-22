import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/field.dart';
import '../models/advisory.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8000';

  static Future<List<Field>> fetchFields() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/fields'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> fieldsJson = data['fields'] as List;
        return fieldsJson.map((json) => Field.fromJson(json)).toList();
      }
      throw Exception('Failed to load fields');
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  static Future<Advisory> generateAdvisory(String fieldId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/advisory'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'field_id': fieldId,
          'use_demo_data': true,
        }),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Advisory.fromJson(data);
      }
      throw Exception('Failed to generate advisory');
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> fetchWeather(String fieldId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/weather/$fieldId'));
      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      }
      throw Exception('Failed to load weather');
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }
}
