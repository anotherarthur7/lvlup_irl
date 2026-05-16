import 'package:flutter_test/flutter_test.dart';

import 'package:lvlup_irl/core/di/injection.dart';

import 'package:lvlup_irl/domain/entities/activity.dart';

import 'package:lvlup_irl/domain/repositories/activity_repository.dart';
import 'package:lvlup_irl/domain/repositories/time_entry_repository.dart';

import 'package:lvlup_irl/presentation/blocs/dashboard/dashboard_bloc.dart';

import '../../../helpers/hive_test_setup.dart';

void main() {
  late DashboardBloc bloc;

  setUpAll(() async {
    await initializeTestHive();
    await setupDependencies();
  });

  setUp(() {
    bloc = DashboardBloc(
      activityRepository: getIt<ActivityRepository>(),
      timeEntryRepository: getIt<TimeEntryRepository>(),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  tearDownAll(() async {
    await cleanTestHive();
  });

  test(
    'load dashboard event works',
    () async {
      bloc.add(
        const LoadDashboardEvent(),
      );

      await Future.delayed(
        const Duration(milliseconds: 300),
      );

      expect(
        bloc.state,
        isA<DashboardLoaded>(),
      );
    },
  );

  test(
    'create activity event works',
    () async {
      final activity = Activity(
        id: 'reading_1',
        name: 'Reading',
        icon: '📚',
        color: 0xFF2196F3,
        createdAt: DateTime.now(),
      );

      bloc.add(
        CreateActivityEvent(
          activity,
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
        state.activities.any(
          (a) => a.name == 'Reading',
        ),
        true,
      );
    },
  );
}