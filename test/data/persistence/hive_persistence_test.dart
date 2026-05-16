// test/data/persistence/hive_persistence_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:lvlup_irl/core/di/injection.dart';

import 'package:lvlup_irl/domain/entities/activity.dart';
import 'package:lvlup_irl/domain/entities/time_entry.dart';

import 'package:lvlup_irl/domain/repositories/activity_repository.dart';
import 'package:lvlup_irl/domain/repositories/time_entry_repository.dart';

import '../../helpers/hive_test_setup.dart';

void main() {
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

  tearDown(() async {
    await cleanTestHive();
  });

  test(
    'Hive persists activities and entries across reopen',
    () async {
      final activity = Activity(
        id: 'persist_activity',
        name: 'Persistence Test',
        icon: '💾',
        color: 0xFF4CAF50,
        createdAt: DateTime.now(),
      );

      final entry = TimeEntry(
        id: 'persist_entry',
        activityId: activity.id,
        duration: 90,
        date: DateTime.now(),
        createdAt: DateTime.now(),
      );

      // save to Hive

      final addActivityResult =
          await activityRepository.addActivity(
        activity,
      );

      final addEntryResult =
          await timeEntryRepository.addEntry(
        entry,
      );

      expect(
        addActivityResult.isRight(),
        true,
      );

      expect(
        addEntryResult.isRight(),
        true,
      );

      // simulate app restart

      await Hive.close();

      await getIt.reset();

      await setupDependencies();

      activityRepository =
          getIt<ActivityRepository>();

      timeEntryRepository =
          getIt<TimeEntryRepository>();

      // verify persisted activity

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
          (a) => a.id == 'persist_activity',
        ),
        true,
      );

      // verify persisted entry

      final entriesResult =
          await timeEntryRepository.getEntries();

      expect(
        entriesResult.isRight(),
        true,
      );

      final entries =
          entriesResult.getOrElse(
        () => [],
      );

      expect(
        entries.any(
          (e) => e.id == 'persist_entry',
        ),
        true,
      );

      // verify total integrity

      final totalResult =
          await timeEntryRepository.getTodayTotal();

      expect(
        totalResult.isRight(),
        true,
      );

      final total =
          totalResult.getOrElse(
        () => 0,
      );

      expect(
        total,
        90,
      );
    },
  );
}