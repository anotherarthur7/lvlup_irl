import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lvlup_irl/presentation/pages/dashboard/widgets/activity_time_picker.dart';

void main() {
  testWidgets(
    'time picker confirms selected minutes',
    (tester) async {
      int? selectedMinutes;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ActivityTimePickerDialog(
              activityId: '1',
              activityName: 'Reading',
              activityIcon: '📚',
              onTimeSelected: (_, minutes) {
                selectedMinutes = minutes;
              },
            ),
          ),
        ),
      );

      expect(
        find.text('Reading'),
        findsOneWidget,
      );

      final addButton = find.textContaining(
        'Добав',
      );

      await tester.ensureVisible(
        addButton,
      );

      await tester.tap(
        addButton,
      );

      await tester.pumpAndSettle();

      expect(
        selectedMinutes,
        isNotNull,
      );

      expect(
        selectedMinutes,
        greaterThan(0),
      );
    },
  );
}