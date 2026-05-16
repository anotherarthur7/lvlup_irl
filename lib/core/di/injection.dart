// lib/core/di/injection.dart

import 'package:get_it/get_it.dart';
import 'package:uuid/uuid.dart';

import '../../data/datasources/local/activity_local_datasource.dart';
import '../../data/datasources/local/time_entry_local_datasource.dart';

import '../../data/repositories/activity_repository_impl.dart';
import '../../data/repositories/time_entry_repository_impl.dart';

import '../../domain/repositories/activity_repository.dart';
import '../../domain/repositories/time_entry_repository.dart';

import '../../domain/usecases/activity/get_activities_usecase.dart';
import '../../domain/usecases/activity/add_activity_usecase.dart';

import '../../domain/usecases/time_entry/get_today_entries_usecase.dart';
import '../../domain/usecases/time_entry/add_time_entry_usecase.dart';

import '../../domain/usecases/activity/update_activity.dart';
import '../../domain/usecases/activity/delete_activity.dart';

import '../../presentation/blocs/dashboard/dashboard_bloc.dart';

import '../../data/datasources/local/progress_note_local_datasource.dart';

import '../../data/repositories/progress_note_repository_impl.dart';

import '../../domain/repositories/progress_note_repository.dart';

final getIt =
    GetIt.instance;

Future<void>
    setupDependencies() async {
  // =========================================================================
  // DATASOURCES
  // =========================================================================

  getIt.registerLazySingleton<
      ActivityLocalDataSource>(
    () =>
        ActivityLocalDataSource(),
  );

  getIt.registerLazySingleton<
      TimeEntryLocalDataSource>(
    () =>
        TimeEntryLocalDataSource(),
  );

  // =========================================================================
  // REPOSITORIES
  // =========================================================================

  getIt.registerLazySingleton<
      ActivityRepository>(
    () =>
        ActivityRepositoryImpl(
      localDataSource:
          getIt(),
    ),
  );

  getIt.registerLazySingleton<
      TimeEntryRepository>(
    () =>
        TimeEntryRepositoryImpl(
      localDataSource:
          getIt(),
    ),
  );

  getIt.registerLazySingleton<
    ProgressNoteRepository>(
  () =>
      ProgressNoteRepositoryImpl(
    localDataSource:
        getIt(),
  ),
);

  getIt.registerLazySingleton<
    ProgressNoteLocalDataSource>(
  () =>
      ProgressNoteLocalDataSource(),
);

  // =========================================================================
  // USE CASES
  // =========================================================================

  getIt.registerLazySingleton(
    () => GetActivitiesUseCase(
      getIt<
          ActivityRepository>(),
    ),
  );

  getIt.registerLazySingleton(
    () => AddActivityUseCase(
      getIt<
          ActivityRepository>(),
    ),
  );

  getIt.registerLazySingleton(
    () =>
        GetTodayEntriesUseCase(
      getIt<
          TimeEntryRepository>(),
    ),
  );

  getIt.registerLazySingleton(
    () =>
        AddTimeEntryUseCase(
      getIt<
          TimeEntryRepository>(),
    ),
  );

  getIt.registerLazySingleton(
    () => UpdateActivity(
      getIt(),
    ),
  );

  getIt.registerLazySingleton(
    () => DeleteActivity(
      getIt(),
    ),
  );

  // =========================================================================
  // BLOCS
  // =========================================================================

getIt.registerFactory(
  () => DashboardBloc(
    activityRepository:
        getIt<
            ActivityRepository>(),

    timeEntryRepository:
        getIt<
            TimeEntryRepository>(),

    progressNoteRepository:
        getIt<
            ProgressNoteRepository>(),
  ),
);

  // =========================================================================
  // UTILS
  // =========================================================================

  getIt.registerLazySingleton(
    () => const Uuid(),
  );
}