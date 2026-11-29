import 'package:flutter_test/flutter_test.dart';

import 'package:akwarium/models/aquarium_reminder.dart';

void main() {
  test('dashboard classification includes tomorrow and excludes completed', () {
    final now = DateTime(2026, 11, 29, 18);
    final tomorrow = _reminder('tomorrow', now.add(const Duration(days: 1)));
    final overdue = _reminder(
      'overdue',
      now.subtract(const Duration(hours: 2)),
    );
    final completed = _reminder(
      'completed',
      now.add(const Duration(days: 2)),
      isCompleted: true,
    );
    final disabled = _reminder(
      'disabled',
      now.add(const Duration(days: 3)),
      isEnabled: false,
    );

    final result = classifyDashboardReminders([
      tomorrow,
      overdue,
      completed,
      disabled,
    ], now: now);

    expect(result.overdue.map((item) => item.id), ['overdue']);
    expect(result.upcoming.map((item) => item.id), ['tomorrow']);
    expect(result.completed.map((item) => item.id), ['completed']);
  });

  test('reminder writes compatible date aliases for both reader models', () {
    final reminder = _reminder('entry', DateTime(2026, 12, 6, 9));
    final map = reminder.toFirestore();

    expect(map['dueDate'], isNotNull);
    expect(map['nextDueDate'], isNotNull);
    expect(map['tankId'], 'tank');
    expect(map['aquariumId'], 'tank');
  });
}

AquariumReminder _reminder(
  String id,
  DateTime dueDate, {
  bool isCompleted = false,
  bool isEnabled = true,
}) {
  return AquariumReminder(
    id: id,
    tankId: 'tank',
    title: id,
    taskType: ReminderTaskType.custom,
    dueDate: dueDate,
    isCompleted: isCompleted,
    isEnabled: isEnabled,
  );
}
