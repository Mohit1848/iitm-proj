import 'package:hive/hive.dart';

part 'advisory.g.dart';

@HiveType(typeId: 1)
class Advisory {
  @HiveField(0)
  final String fieldId;

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final String priority;

  @HiveField(3)
  final List<String> actions;

  @HiveField(4)
  final List<String> reasons;

  @HiveField(5)
  final double fusedScore;

  @HiveField(6)
  final bool isRead;

  Advisory({
    required this.fieldId,
    required this.timestamp,
    required this.priority,
    required this.actions,
    required this.reasons,
    required this.fusedScore,
    this.isRead = false,
  });

  factory Advisory.fromJson(Map<String, dynamic> json) {
    return Advisory(
      fieldId: json['field_id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      priority: json['priority'] as String,
      actions: List<String>.from(json['actions'] as List),
      reasons: List<String>.from(json['reasons'] as List),
      fusedScore: (json['fused_score'] as num).toDouble(),
      isRead: json.containsKey('is_read') ? json['is_read'] as bool : false,
    );
  }

  Map<String, dynamic> toJson() => {
        'field_id': fieldId,
        'timestamp': timestamp.toIso8601String(),
        'priority': priority,
        'actions': actions,
        'reasons': reasons,
        'fused_score': fusedScore,
        'is_read': isRead,
      };

  String get priorityEmoji {
    switch (priority) {
      case 'high':
        return '🔴';
      case 'medium':
        return '🟡';
      default:
        return '🟢';
    }
  }
}

