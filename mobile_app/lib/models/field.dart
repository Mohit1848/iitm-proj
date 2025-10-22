import 'package:hive/hive.dart';

part 'field.g.dart';

@HiveType(typeId: 0)
class Field {
  @HiveField(0)
  final String fieldId;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String crop;

  @HiveField(3)
  final String stage;

  @HiveField(4)
  final double areaM2;

  @HiveField(5)
  final double lat;

  @HiveField(6)
  final double lon;

  @HiveField(7)
  final DateTime lastUpdated;

  Field({
    required this.fieldId,
    required this.name,
    required this.crop,
    required this.stage,
    required this.areaM2,
    required this.lat,
    required this.lon,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  factory Field.fromJson(Map<String, dynamic> json) {
    return Field(
      fieldId: json['field_id'] as String,
      name: json['name'] as String,
      crop: json['crop'] as String,
      stage: json['stage'] as String,
      areaM2: (json['area_m2'] as num).toDouble(),
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
      lastUpdated: json.containsKey('last_updated') && json['last_updated'] != null
          ? DateTime.parse(json['last_updated'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'field_id': fieldId,
        'name': name,
        'crop': crop,
        'stage': stage,
        'area_m2': areaM2,
        'lat': lat,
        'lon': lon,
        'last_updated': lastUpdated.toIso8601String(),
      };
}
