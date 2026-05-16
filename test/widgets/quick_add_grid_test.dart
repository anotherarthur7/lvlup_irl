import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lvlup_irl/domain/entities/activity.dart';

import 'package:lvlup_irl/presentation/pages/dashboard/widgets/quick_add_grid.dart';

void main() {
  group(
    'QuickAddGrid',
    () {
      testWidgets(
        'displays activity icons and names',
        (tester) async {
          tester.view.physicalSize =
              const Size(1400, 2200);

          tester.view.devicePixelRatio = 1.0;

          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          final activities = [
            Activity(
              id: '1',
              name: 'Английский',
              icon: '🇬🇧',
              color: 0xFF9B7BFF,
              createdAt: DateTime.now(),
            ),
            Activity(
              id: '2',
              name: 'Спорт',
              icon: '💪',
              color: 0xFF4CAF50,
              createdAt: DateTime.now(),
            ),
          ];

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: QuickAddGrid(
                  activities: activities,
                  onQuickAdd:
                      (activity, minutes) {},
                ),
              ),
            ),
          );

          await tester.pumpAndSettle();

          expect(
            find.text('Английский'),
            findsOneWidget,
          );

          expect(
            find.text('Спорт'),
            findsOneWidget,
          );

          expect(
            find.text('🇬🇧'),
            findsOneWidget,
          );

          expect(
            find.text('💪'),
            findsOneWidget,
          );
        },
      );
    },
  );
}