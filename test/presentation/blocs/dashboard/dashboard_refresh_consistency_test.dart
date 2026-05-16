// test/presentation/blocs/dashboard/dashboard_refresh_consistency_test.dart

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

  setUp(() {
    bloc = DashboardBloc(
      activityRepository: activityRepository,
      timeEntryRepository: timeEntryRepository,
    );
  });

  tearDown(() async {
    await cleanTestHive();
  });

  test(
    'RefreshDashboardEvent preserves dashboard consistency',
    () async {
      final activity = Activity(
        id: 'refresh_activity',
        name: 'Refresh Test',
        icon: '🔄',
        color: 0xFF2196F3,
        createdAt: DateTime.now(),
      );

      await activityRepository.addActivity(
        activity,
      );

      final entry1 = TimeEntry(
        id: 'refresh_entry_1',
        activityId: activity.id,
        duration: 30,
        date: DateTime.now(),
        createdAt: DateTime.now(),
      );

      final entry2 = TimeEntry(
        id: 'refresh_entry_2',
        activityId: activity.id,
        duration: 45,
        date: DateTime.now(),
        createdAt: DateTime.now(),
      );

      await timeEntryRepository.addEntry(entry1);
      await timeEntryRepository.addEntry(entry2);

      bloc.add(const LoadDashboardEvent());

      await Future.delayed(
        const Duration(milliseconds: 300),
      );

      final initialState =
          bloc.state as DashboardLoaded;

      expect(
        initialState.todayEntries.length,
        2,
      );

      expect(
        initialState.todayTotal,
        75,
      );

      // refresh dashboard

      bloc.add(const RefreshDashboardEvent());

      await Future.delayed(
        const Duration(milliseconds: 300),
      );

      final refreshedState =
          bloc.state as DashboardLoaded;

      // consistency checks

      expect(
        refreshedState.todayEntries.length,
        2,
      );

      expect(
        refreshedState.todayTotal,
        75,
      );

      expect(
        refreshedState.activities.length,
        1,
      );

      // ensure refresh did NOT duplicate entries

      final ids =
          refreshedState.todayEntries
              .map((e) => e.id)
              .toList();

      expect(
        ids.toSet().length,
        ids.length,
      );
    },
  );
}