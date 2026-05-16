import 'package:flutter_test/flutter_test.dart';
import 'package:lvlup_irl/domain/entities/time_entry.dart';

void main() {
  test('TimeEntry entity can be created', () {
    final now = DateTime.now();
    final entry = TimeEntry(
      id: '1',
      activityId: 'act-1',
      duration: 30,
      date: now,
      createdAt: now,
      updatedAt: null,
      note: 'Test note',
    );
    
    expect(entry.id, '1');
    expect(entry.activityId, 'act-1');
    expect(entry.duration, 30);
    expect(entry.date, now);
    expect(entry.note, 'Test note');
  });
}