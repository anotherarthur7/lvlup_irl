// ============================================================================
// Файл: lib/core/di/injection.dart
// Назначение: Настройка внедрения зависимостей (Dependency Injection)
// Используемый пакет: get_it
// ============================================================================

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
import '../../presentation/blocs/dashboard/dashboard_bloc.dart';
import '../../services/supabase_service.dart';

import '../../domain/usecases/activity/update_activity.dart';
import '../../domain/usecases/activity/delete_activity.dart';

/// Глобальный экземпляр контейнера внедрения зависимостей
final getIt = GetIt.instance;

/// Инициализация всех зависимостей приложения
Future<void> setupDependencies() async {
  // ==========================================================================
  // Слой данных (Data Layer) - источники данных
  // ==========================================================================
  
  getIt.registerLazySingleton<ActivityLocalDataSource>(
    () => ActivityLocalDataSource(),
  );
  getIt.registerLazySingleton<TimeEntryLocalDataSource>(
    () => TimeEntryLocalDataSource(),
  );
  

  // ==========================================================================
  // Слой данных (Data Layer) - репозитории
  // ==========================================================================
  
  getIt.registerLazySingleton<ActivityRepository>(
    () => ActivityRepositoryImpl(
      localDataSource: getIt(),
    ),
  );

  getIt.registerLazySingleton<TimeEntryRepository>(
    () => TimeEntryRepositoryImpl(
      localDataSource: getIt(),
    ),
  );

  // ==========================================================================
  // Бизнес-слой (Domain Layer) - сценарии использования
  // ==========================================================================
  
  getIt.registerLazySingleton(
    () => GetActivitiesUseCase(getIt<ActivityRepository>()),
  );
  getIt.registerLazySingleton(
    () => AddActivityUseCase(getIt<ActivityRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetTodayEntriesUseCase(getIt<TimeEntryRepository>()),
  );
  getIt.registerLazySingleton(
    () => AddTimeEntryUseCase(getIt<TimeEntryRepository>()),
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

  // ==========================================================================
  // Слой представления (Presentation Layer) - BLoC (только одна регистрация!)
  // ==========================================================================
  
  getIt.registerFactory(
    () => DashboardBloc(
      activityRepository: getIt<ActivityRepository>(),
      timeEntryRepository: getIt<TimeEntryRepository>(),
    ),
  );

  // ==========================================================================
  // Сервисы
  // ==========================================================================
  
  getIt.registerLazySingleton<SupabaseService>(() => SupabaseService());
  
  // ==========================================================================
  // Утилиты
  // ==========================================================================
  
  getIt.registerLazySingleton(() => const Uuid());
}