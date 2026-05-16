// test/presentation/blocs/dashboard/dashboard_create_activity_consistency_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:lvlup_irl/core/di/injection.dart';

import 'package:lvlup_irl/domain/entities/activity.dart';
import 'package:lvlup_irl/domain/entities/time_entry.dart';

import 'package:lvlup_irl/domain/repositories/activity_repository.dart';
import 'package:lvlup_irl/domain/repositories/time_entry_repository.dart';

import 'package:lvlup_irl/presentation/blocs/dashboard/dashboard_bloc.dart';

import '../../../helpers/hive_test_setup.dart';

void main() {
  late DashboardBloc bloc;

  late ActivityRepository activityRepository;
  late TimeEntryRepository timeEntryRepository;

  setUpAll(() async {
    await initializeTestHive();
    await setupDependencies();

    activityRepository =
        getIt<ActivityRepository>();

    timeEntryRepository =
        getIt<TimeEntryRepository>();
  });

  setUp(() async {
    bloc = DashboardBloc(
      activityRepository: activityRepository,
      timeEntryRepository: timeEntryRepository,
    );

    await cleanTestHive();
  });

  tearDown(() async {
    await bloc.close();
  });

  test(
    'CreateActivityEvent preserves dashboard consistency',
    () async {
      // existing activity

      final existingActivity = Activity(
        id: 'existing_activity',
        name: 'Existing',
        icon: '🔥',
        color: 0xFFFF5722,
        createdAt: DateTime.now(),
      );

      await activityRepository.addActivity(
        existingActivity,
      );

      // existing entry

      final entry = TimeEntry(
        id: 'existing_entry',
        activityId: existingActivity.id,
        duration: 60,
        date: DateTime.now(),
        createdAt: DateTime.now(),
      );

      await timeEntryRepository.addEntry(
        entry,
      );

      // initial load

      bloc.add(const LoadDashboardEvent());

      await Future.delayed(
        const Duration(milliseconds: 300),
      );

      final initialState =
          bloc.state as DashboardLoaded;

      expect(
        initialState.activities.length,
        1,
      );

      expect(
        initialState.todayEntries.length,
        1,
      );

      expect(
        initialState.todayTotal,
        60,
      );

      // create new activity

      final newActivity = Activity(
        id: 'new_activity',
        name: 'New Activity',
        icon: '✨',
        color: 0xFF2196F3,
        createdAt: DateTime.now(),
      );

      bloc.add(
        CreateActivityEvent(
          newActivity,
        ),
      );

      await Future.delayed(
        const Duration(milliseconds: 300),
      );

      final updatedState =
          bloc.state as DashboardLoaded;

      // activities updated

      expect(
        updatedState.activities.length,
        2,
      );

      expect(
        updatedState.activities.any(
          (a) => a.id == 'new_activity',
        ),
        true,
      );

      // old entries preserved

      expect(
        updatedState.todayEntries.length,
        1,
      );

      expect(
        updatedState.todayEntries.first.id,
        'existing_entry',
      );

      // total preserved

      expect(
        updatedState.todayTotal,
        60,
      );

      // ensure no duplicate activities

      final ids =
          updatedState.activities
              .map((a) => a.id)
              .toList();

      expect(
        ids.toSet().length,
        ids.length,
      );
    },
  );
}