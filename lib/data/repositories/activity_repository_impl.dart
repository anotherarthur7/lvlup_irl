// ============================================================================
// Файл: lib/data/repositories/activity_repository_impl.dart
// Назначение: Реализация репозитория для работы с активностями
// ============================================================================
import 'package:dartz/dartz.dart';
import '../../domain/entities/activity.dart';
import '../../domain/repositories/activity_repository.dart';
import '../datasources/local/activity_local_datasource.dart';
import '../models/activity_model.dart';

/// Реализация репозитория активностей
/// Преобразует модели данных (ActivityModel) в бизнес-сущности (Activity)
/// и обратно. Использует Either<Exception, T> для обработки ошибок.
class ActivityRepositoryImpl implements ActivityRepository {
  final ActivityLocalDataSource localDataSource;

  ActivityRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Exception, List<Activity>>> getActivities() async {
    try {
      final models = await localDataSource.getAll();
      final entities = models.map((m) => m.toEntity()).toList();
      return Right(entities);
    } catch (e) {
      return Left(Exception('Failed to load activities: $e'));
    }
  }

  @override
  Future<Either<Exception, Activity>> addActivity(Activity activity) async {
    try {
      final model = ActivityModel.fromEntity(activity);
      final saved = await localDataSource.create(model);
      return Right(saved.toEntity());
    } catch (e) {
      return Left(Exception('Failed to add activity: $e'));
    }
  }

  @override
  Future<Either<Exception, void>> updateActivity(Activity activity) async {
    try {
      final model = ActivityModel.fromEntity(activity);
      await localDataSource.update(model);
      return const Right(null);
    } catch (e) {
      return Left(Exception('Failed to update activity: $e'));
    }
  }

  @override
  Future<Either<Exception, void>> deleteActivity(String id) async {
    try {
      await localDataSource.delete(id);
      return const Right(null);
    } catch (e) {
      return Left(Exception('Failed to delete activity: $e'));
    }
  }

  @override
  Future<void> update(
    Activity activity,
  ) async {
    await localDataSource.update(
      ActivityModel(
        id: activity.id,
        name: activity.name,
        icon: activity.icon,
        color: activity.color,
        createdAt:
            activity.createdAt,
      ),
    );
  }

  @override
  Future<void> delete(
    String id,
  ) async {
    await localDataSource.delete(id);
  }
}