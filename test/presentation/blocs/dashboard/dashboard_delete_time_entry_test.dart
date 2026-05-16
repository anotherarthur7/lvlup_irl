import 'package:flutter_test/flutter_test.dart';

import 'package:lvlup_irl/domain/entities/activity.dart';
import 'package:lvlup_irl/domain/entities/time_entry.dart';

import 'package:lvlup_irl/domain/repositories/activity_repository.dart';
import 'package:lvlup_irl/domain/repositories/time_entry_repository.dart';

import 'package:lvlup_irl/presentation/blocs/dashboard/dashboard_bloc.dart';

import '../../../helpers/hive_test_setup.dart';

import 'package:lvlup_irl/core/di/injection.dart';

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
    await bloc.close();
  });

  tearDownAll(() async {
    await cleanTestHive();
  });

  test(
    'DeleteTimeEntryEvent removes entry and updates total',
    () async {
      final activity = Activity(
        id: 'delete_test_activity',
        name: 'Delete Test',
        icon: '🔥',
        color: 0xFFFF5722,
        createdAt: DateTime.now(),
      );

      await activityRepository.addActivity(
        activity,
      );

      final entry = TimeEntry(
        id: 'delete_test_entry',
        activityId: activity.id,
        duration: 60,
        date: DateTime.now(),
        createdAt: DateTime.now(),
      );

      await timeEntryRepository.addEntry(
        entry,
      );

      bloc.add(
        const LoadDashboardEvent(),
      );

      await Future.delayed(
        const Duration(milliseconds: 200),
      );

      bloc.add(
        const DeleteTimeEntryEvent(
          'delete_test_entry',
        ),
      );

      await Future.delayed(
        const Duration(milliseconds: 300),
      );

      expect(
        bloc.state,
        isA<DashboardLoaded>(),
      );

      final state =
          bloc.state as DashboardLoaded;

      expect(
        state.todayEntries.any(
          (e) => e.id == 'delete_test_entry',
        ),
        false,
      );

      expect(
        state.todayTotal,
        0,
      );
    },
  );
}