import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_tracker/core/services/reminder_service.dart';
import 'package:migraine_tracker/features/tracker/models/migraine_entry.dart';

void main() {
  test('suppresses today notifications when any entry exists for today', () {
    final today = DateTime(2026, 12, 31, 10, 0);
    final entries = [
      MigraineEntry(
        date: DateTime(2026, 12, 31, 8, 30),
        hadMigraine: true,
        intensity: 6,
        painkillers: false,
        notes: '',
      ),
    ];

    expect(
      ReminderService.shouldSuppressTodayNotifications(
        entries: entries,
        now: today,
      ),
      isTrue,
    );
  });

  test('does not suppress today notifications when only older logs exist', () {
    final today = DateTime(2026, 12, 31, 10, 0);
    final entries = [
      MigraineEntry(
        date: DateTime(2026, 12, 30, 21, 0),
        hadMigraine: true,
        intensity: 5,
        painkillers: false,
        notes: '',
      ),
    ];

    expect(
      ReminderService.shouldSuppressTodayNotifications(
        entries: entries,
        now: today,
      ),
      isFalse,
    );
  });

  test('explicit hasLoggedToday flag suppresses even with empty list', () {
    expect(
      ReminderService.shouldSuppressTodayNotifications(
        entries: const [],
        hasLoggedToday: true,
        now: DateTime(2026, 12, 31),
      ),
      isTrue,
    );
  });
}
