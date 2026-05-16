import 'package:flutter_test/flutter_test.dart';
import 'package:lvlup_irl/domain/entities/activity.dart';

void main() {
  test('Activity entity can be created', () {
    final now = DateTime.now();
    final activity = Activity(
      id: '1',
      name: 'Английский',
      icon: '🇬🇧',
      color: 0xFF9B7BFF,
      createdAt: now,
    );
    
    expect(activity.id, '1');
    expect(activity.name, 'Английский');
    expect(activity.icon, '🇬🇧');
    expect(activity.color, 0xFF9B7BFF);
    expect(activity.createdAt, now);
    expect(activity.isActive, true);
  });
}