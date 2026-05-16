import 'package:flutter_test/flutter_test.dart';

import 'package:lvlup_irl/core/di/injection.dart';

import 'package:lvlup_irl/domain/entities/activity.dart';


import 'package:lvlup_irl/services/sync_service.dart';

import '../helpers/hive_test_setup.dart';

import 'package:lvlup_irl/domain/repositories/activity_repository.dart';

import 'package:lvlup_irl/domain/repositories/time_entry_repository.dart';

import 'package:lvlup_irl/data/repositories/activity_repository_impl.dart';

import 'package:lvlup_irl/data/repositories/time_entry_repository_impl.dart';

void main() {

late SyncService syncService;

late ActivityRepositoryImpl activityRepository;

late TimeEntryRepositoryImpl timeEntryRepository;

setUpAll(() async {
  await initializeTestHive();

  await setupDependencies();

  activityRepository =
      getIt<ActivityRepository>()
          as ActivityRepositoryImpl;

  timeEntryRepository =
      getIt<TimeEntryRepository>()
          as TimeEntryRepositoryImpl;

  syncService = SyncService(
    activityRepo: activityRepository,
    timeEntryRepo: timeEntryRepository,
  );
});

  tearDownAll(() async {
    await cleanTestHive();
  });

  test(
    'offline sync keeps unsynced activities queued',
    () async {
      final activity = Activity(
        id: 'offline_activity',
        name: 'Offline Activity',
        icon: '📴',
        color: 0xFF2196F3,
        createdAt: DateTime.now(),
      );

      final addResult =
          await activityRepository.addActivity(
        activity,
      );

      expect(
        addResult.isRight(),
        true,
      );

      // simulate failed sync
      try {
        await syncService.syncActivities();
      } catch (_) {}

      final activitiesResult =
          await activityRepository.getActivities();

      expect(
        activitiesResult.isRight(),
        true,
      );

      final activities =
          activitiesResult.getOrElse(
        () => [],
      );

      expect(
        activities.any(
          (a) => a.id == 'offline_activity',
        ),
        true,
      );
    },
  );
}