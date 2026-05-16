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
  });

  setUp(() async {
    activityRepository =
        getIt<ActivityRepository>();

    timeEntryRepository =
        getIt<TimeEntryRepository>();

    bloc = DashboardBloc(
      activityRepository:
          activityRepository,
      timeEntryRepository:
          timeEntryRepository,
    );

    final activity = Activity(
      id: 'activity_1',
      name: 'Workout',
      icon: '💪',
      color: 0xFF4CAF50,
      createdAt: DateTime.now(),
    );

    await activityRepository.addActivity(
      activity,
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  tearDownAll(() async {
    await cleanTestHive();
  });

  test(
    'AddTimeEntryEvent adds entry and updates total',
    () async {
      final entry = TimeEntry(
        id: 'entry_1',
        activityId: 'activity_1',
        duration: 30,
        date: DateTime.now(),
        createdAt: DateTime.now(),
      );

      bloc.add(
        AddTimeEntryEvent(
          entry,
        ),
      );

      await Future.delayed(
        const Duration(milliseconds: 400),
      );

      expect(
        bloc.state,
        isA<DashboardLoaded>(),
      );

      final state =
          bloc.state as DashboardLoaded;

      expect(
        state.todayEntries.length,
        1,
      );

      expect(
        state.todayTotal,
        30,
      );

      expect(
        state.todayEntries.first.activityId,
        'activity_1',
      );
    },
  );
}