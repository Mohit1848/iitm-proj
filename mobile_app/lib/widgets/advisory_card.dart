import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/advisory.dart';

class AdvisoryCard extends StatelessWidget {
  final Advisory advisory;
  final bool compact;
  final bool showFieldName;

  const AdvisoryCard({
    super.key,
    required this.advisory,
    this.compact = false,
    this.showFieldName = false,
  });

  Color _getPriorityColor(BuildContext context, String priority) {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = _getPriorityColor(context, advisory.priority);
    final dateFormat = DateFormat('MMM d, HH:mm');

    return Card(
      elevation: compact ? 1 : 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  advisory.priorityEmoji,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showFieldName)
                        Text(
                          advisory.fieldId,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      Text(
                        advisory.priority.toUpperCase(),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: priorityColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
                Text(
                  dateFormat.format(advisory.timestamp),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const Divider(height: 24),
            if (!compact) ...[
              Text(
                'Actions',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              ...advisory.actions.map(
                (action) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontSize: 16)),
                      Expanded(child: Text(action)),
                    ],
                  ),
                ),
              ),
              if (advisory.reasons.isNotEmpty) ...[
                const SizedBox(height: 16),
                ExpansionTile(
                  title: const Text('Technical Details'),
                  tilePadding: EdgeInsets.zero,
                  children: advisory.reasons
                      .map(
                        (reason) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            reason,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ] else ...[
              Text(
                advisory.actions.first,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
