import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/features/settings/models/app_settings.dart';

class MedicationReminderTile extends StatelessWidget {
  const MedicationReminderTile({
    super.key,
    required this.reminder,
    required this.timeLabel,
    required this.onChanged,
    required this.onEdit,
    required this.onDelete,
  });

  final MedicationReminder reminder;
  final String timeLabel;
  final ValueChanged<bool> onChanged;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 12, right: 4),
      leading: Switch(value: reminder.enabled, onChanged: onChanged),
      title: Text(
        reminder.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        '${reminder.enabled ? 'Daily' : 'Paused'} · $timeLabel',
        style: TextStyle(
          fontSize: 12,
          color: scheme.mutedText,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Edit medication reminder',
            onPressed: onEdit,
            icon: Icon(Icons.edit_outlined, size: 18, color: scheme.mutedText),
          ),
          IconButton(
            tooltip: 'Delete medication reminder',
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline_rounded, size: 18, color: scheme.mutedText),
          ),
        ],
      ),
    );
  }
}
