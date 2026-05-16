import 'package:flutter_test/flutter_test.dart';

import 'package:lvlup_irl/core/di/injection.dart';

import 'package:lvlup_irl/domain/entities/activity.dart';

import 'package:lvlup_irl/domain/repositories/activity_repository.dart';

import '../helpers/hive_test_setup.dart';

void main() {
  late ActivityRepository repository;

  setUpAll(() async {
    await initializeTestHive();

    await setupDependencies();

    repository =
        getIt<ActivityRepository>();
  });

  tearDownAll(() async {
    await cleanTestHive();
  });

  test(
    'latest activity update wins during conflict resolution',
    () async {
      final original = Activity(
        id: 'conflict_activity',
        name: 'Old Name',
        icon: '🔥',
        color: 0xFFFF5722,
        createdAt: DateTime.now(),
      );

      await repository.addActivity(original);

      final updated = Activity(
        id: 'conflict_activity',
        name: 'New Name',
        icon: '🔥',
        color: 0xFFFF5722,
        createdAt: original.createdAt,
      );

      await repository.updateActivity(updated);

      final result =
          await repository.getActivities();

      expect(
        result.isRight(),
        true,
      );

      final activities =
          result.getOrElse(() => []);

      final resolved =
          activities.firstWhere(
        (a) => a.id == 'conflict_activity',
      );

      expect(
        resolved.name,
        'New Name',
      );
    },
  );
}