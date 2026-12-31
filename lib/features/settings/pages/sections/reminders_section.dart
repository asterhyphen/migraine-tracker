import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/features/settings/models/app_settings.dart';
import '../widgets/settings_card.dart';
import '../widgets/settings_row.dart';
import '../widgets/medication_reminder_tile.dart';

class RemindersSection extends StatelessWidget {
  const RemindersSection({
    super.key,
    required this.dailyReminderEnabled,
    required this.staleReminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
    required this.staleReminderDays,
    required this.forceDailyReminder,
    required this.dailyReminderMessage,
    required this.staleReminderMessage,
    required this.medicationReminders,
    required this.formatReminderTime,
    required this.onToggleDailyReminder,
    required this.onToggleStaleReminder,
    required this.onEditDailyMessage,
    required this.onEditStaleMessage,
    required this.onToggleForceDailyReminder,
    required this.onPickReminderTime,
    required this.onPickStaleReminderDays,
    required this.onAddMedicationReminder,
    required this.onEditMedicationReminder,
    required this.onToggleMedicationReminder,
    required this.onDeleteMedicationReminder,
    required this.formatMedicationReminderTime,
    required this.dailySurveyEnabled,
    required this.dailySurveyHour,
    required this.dailySurveyMinute,
    required this.formatSurveyTime,
    required this.onToggleDailySurvey,
    required this.onPickSurveyTime,
  });

  final bool dailyReminderEnabled;
  final bool staleReminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final int staleReminderDays;
  final bool forceDailyReminder;
  final String dailyReminderMessage;
  final String staleReminderMessage;
  final List<MedicationReminder> medicationReminders;
  final String Function(BuildContext) formatReminderTime;
  final ValueChanged<bool> onToggleDailyReminder;
  final ValueChanged<bool> onToggleStaleReminder;
  final VoidCallback onEditDailyMessage;
  final VoidCallback onEditStaleMessage;
  final ValueChanged<bool> onToggleForceDailyReminder;
  final VoidCallback onPickReminderTime;
  final VoidCallback onPickStaleReminderDays;
  final VoidCallback onAddMedicationReminder;
  final Function(MedicationReminder) onEditMedicationReminder;
  final Function(MedicationReminder, bool) onToggleMedicationReminder;
  final Function(MedicationReminder) onDeleteMedicationReminder;
  final String Function(BuildContext, MedicationReminder)
  formatMedicationReminderTime;
  final bool dailySurveyEnabled;
  final int dailySurveyHour;
  final int dailySurveyMinute;
  final String Function(BuildContext) formatSurveyTime;
  final ValueChanged<bool> onToggleDailySurvey;
  final VoidCallback onPickSurveyTime;

  String _shortPreview(String value) {
    const max = 44;
    if (value.length <= max) return value;
    return '${value.substring(0, max).trim()}...';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rows = <Widget>[];

    void addRow(Widget row) {
      if (rows.isNotEmpty) {
        rows.add(Divider(height: 1, indent: 16, endIndent: 16, color: scheme.hairline));
      }
      rows.add(row);
    }

    // Quiet policy banner: reminders pause automatically once logged today.
    addRow(
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.notifications_paused_outlined,
              size: 16,
              color: scheme.mutedText,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Check-in and log reminders pause on days you have already logged. Medication reminders stay active.',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.mutedText,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    // 1. Daily log reminder + time + message grouped together
    addRow(
      SwitchListTile(
        value: dailyReminderEnabled,
        onChanged: onToggleDailyReminder,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        secondary: Icon(
          Icons.notifications_none_rounded,
          size: 18,
          color: scheme.mutedText,
        ),
        title: const Text(
          'Daily log reminder',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          dailyReminderEnabled
              ? 'At ${formatReminderTime(context)}'
              : 'Off',
          style: TextStyle(fontSize: 12, color: scheme.mutedText),
        ),
      ),
    );
    if (dailyReminderEnabled) {
      addRow(
        SettingsRow(
          icon: Icons.schedule_outlined,
          title: 'Daily reminder time',
          value: formatReminderTime(context),
          onTap: onPickReminderTime,
        ),
      );
      addRow(
        SettingsRow(
          icon: Icons.edit_note_rounded,
          title: 'Reminder message',
          value: _shortPreview(dailyReminderMessage),
          onTap: onEditDailyMessage,
        ),
      );
    }

    // 2. Daily check-in survey + time grouped together
    addRow(
      SwitchListTile(
        value: dailySurveyEnabled,
        onChanged: onToggleDailySurvey,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        secondary: Icon(
          Icons.quiz_outlined,
          size: 18,
          color: scheme.mutedText,
        ),
        title: const Text(
          'Daily check-in survey',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          dailySurveyEnabled
              ? 'Quick Yes/No prompt at ${formatSurveyTime(context)}'
              : 'Off',
          style: TextStyle(fontSize: 12, color: scheme.mutedText),
        ),
      ),
    );
    if (dailySurveyEnabled) {
      addRow(
        SettingsRow(
          icon: Icons.access_time_outlined,
          title: 'Survey time',
          value: formatSurveyTime(context),
          onTap: onPickSurveyTime,
        ),
      );
    }

    // 3. Gentle check-in + delay + message grouped together
    addRow(
      SwitchListTile(
        value: staleReminderEnabled,
        onChanged: onToggleStaleReminder,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        secondary: Icon(
          Icons.event_repeat_outlined,
          size: 18,
          color: scheme.mutedText,
        ),
        title: const Text(
          'Gentle check-in',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          staleReminderEnabled
              ? 'After $staleReminderDays days without a log'
              : 'Off',
          style: TextStyle(fontSize: 12, color: scheme.mutedText),
        ),
      ),
    );
    if (staleReminderEnabled) {
      addRow(
        SettingsRow(
          icon: Icons.calendar_today_outlined,
          title: 'Check-in delay',
          value: '$staleReminderDays days after last log',
          onTap: onPickStaleReminderDays,
        ),
      );
      addRow(
        SettingsRow(
          icon: Icons.edit_note_rounded,
          title: 'Check-in message',
          value: _shortPreview(staleReminderMessage),
          onTap: onEditStaleMessage,
        ),
      );
    }

    // 4. Medication reminders
    addRow(
      SettingsRow(
        icon: Icons.medication_outlined,
        title: 'Medication reminders',
        value: medicationReminders.isEmpty
            ? 'Add a scheduled reminder'
            : '${medicationReminders.length} saved · tap to add',
        onTap: onAddMedicationReminder,
      ),
    );
    for (final reminder in medicationReminders) {
      addRow(
        MedicationReminderTile(
          reminder: reminder,
          timeLabel: formatMedicationReminderTime(context, reminder),
          onChanged: (value) => onToggleMedicationReminder(reminder, value),
          onEdit: () => onEditMedicationReminder(reminder),
          onDelete: () => onDeleteMedicationReminder(reminder),
        ),
      );
    }

    return SettingsCard(child: Column(children: rows));
  }
}
