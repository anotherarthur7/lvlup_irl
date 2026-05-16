// test/data/repositories/activity_repository_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:lvlup_irl/core/di/injection.dart';

import 'package:lvlup_irl/domain/entities/activity.dart';
import 'package:lvlup_irl/domain/repositories/activity_repository.dart';

import '../../helpers/hive_test_setup.dart';

void main() {
  late ActivityRepository repository;

  setUpAll(() async {
    await initializeTestHive();

    await setupDependencies();

    repository = getIt<ActivityRepository>();
  });

  tearDownAll(() async {
    await cleanTestHive();
  });

  test(
    'can save and retrieve activities',
    () async {
      final activity = Activity(
        id: 'repo_test',
        name: 'Repository Test',
        icon: '🔥',
        color: 0xFFFF5722,
        createdAt: DateTime.now(),
      );

      final addResult =
          await repository.addActivity(
        activity,
      );

      expect(
        addResult.isRight(),
        true,
      );

      final getResult =
          await repository.getActivities();

      expect(
        getResult.isRight(),
        true,
      );

      final activities =
          getResult.getOrElse(
        () => [],
      );

      expect(
        activities.any(
          (a) => a.id == 'repo_test',
        ),
        true,
      );
    },
  );
}