// test/presentation/blocs/dashboard/dashboard_bloc_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:lvlup_irl/core/di/injection.dart';

import 'package:lvlup_irl/presentation/blocs/dashboard/dashboard_bloc.dart';

import 'package:lvlup_irl/domain/entities/activity.dart';
import 'package:lvlup_irl/domain/entities/time_entry.dart';

import 'package:lvlup_irl/domain/repositories/activity_repository.dart';
import 'package:lvlup_irl/domain/repositories/time_entry_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await setupDependencies();
  });

  group(
    'DashboardBloc basic tests',
    () {
      late DashboardBloc bloc;

      setUp(() {
        bloc = DashboardBloc(
          activityRepository:
              getIt<ActivityRepository>(),
          timeEntryRepository:
              getIt<TimeEntryRepository>(),
        );
      });

      tearDown(() async {
        await bloc.close();
      });

      test(
        'initial state should be DashboardInitial',
        () {
          expect(
            bloc.state,
            isA<DashboardInitial>(),
          );
        },
      );

      test(
        'DashboardLoaded stores data correctly',
        () {
          final activities = [
            Activity(
              id: '1',
              name: 'Спорт',
              icon: '💪',
              color: 0xFF4CAF50,
              createdAt: DateTime.now(),
              isActive: true,
            ),
          ];

          final entries = [
            TimeEntry(
              id: '1',
              activityId: '1',
              duration: 45,
              date: DateTime.now(),
              createdAt: DateTime.now(),
            ),
          ];

          final state = DashboardLoaded(
            activities: activities,
            todayEntries: entries,
            todayTotal: 45,
          );

          expect(
            state.activities.length,
            1,
          );

          expect(
            state.todayEntries.length,
            1,
          );

          expect(
            state.todayTotal,
            45,
          );
        },
      );

      test(
        'DashboardError stores message',
        () {
          const state = DashboardError(
            'Ошибка',
          );

          expect(
            state.message,
            'Ошибка',
          );
        },
      );

      test(
        'AddTimeEntryEvent stores entry',
        () {
          final entry = TimeEntry(
            id: '1',
            activityId: 'activity_1',
            duration: 30,
            date: DateTime.now(),
            createdAt: DateTime.now(),
          );

          final event = AddTimeEntryEvent(entry);

          expect(
            event.entry.activityId,
            'activity_1',
          );

          expect(
            event.entry.duration,
            30,
          );
        },
      );

      test(
        'CreateActivityEvent stores activity',
        () {
          final activity = Activity(
            id: '1',
            name: 'Чтение',
            icon: '📚',
            color: 0xFF2196F3,
            createdAt: DateTime.now(),
          );

          final event = CreateActivityEvent(
            activity,
          );

          expect(
            event.activity.name,
            'Чтение',
          );

          expect(
            event.activity.icon,
            '📚',
          );

          expect(
            event.activity.color,
            0xFF2196F3,
          );
        },
      );
    },
  );
}