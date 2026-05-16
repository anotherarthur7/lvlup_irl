import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lvlup_irl/domain/entities/activity.dart';
import 'package:lvlup_irl/domain/entities/time_entry.dart';

import 'package:lvlup_irl/presentation/pages/dashboard/widgets/today_summary.dart';

void main() {
  testWidgets(
    'TodaySummary shows entries and total time',
    (tester) async {
      final activity = Activity(
        id: '1',
        name: 'Reading',
        icon: '📚',
        color: 0xFF2196F3,
        createdAt: DateTime.now(),
      );

      final entry = TimeEntry(
        id: '1',
        activityId: '1',
        duration: 45,
        date: DateTime.now(),
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodaySummary(
              entries: [entry],
              totalMinutes: 45,
              activitiesMap: {
                '1': activity,
              },
            ),
          ),
        ),
      );

      expect(
        find.text('Reading'),
        findsOneWidget,
      );

      expect(
        find.textContaining('45'),
        findsWidgets,
      );
    },
  );
}