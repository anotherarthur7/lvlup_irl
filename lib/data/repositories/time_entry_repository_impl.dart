// lib/data/repositories/time_entry_repository_impl.dart

import 'package:dartz/dartz.dart';

import '../../domain/entities/time_entry.dart';
import '../../domain/repositories/time_entry_repository.dart';

import '../datasources/local/time_entry_local_datasource.dart';
import '../models/time_entry_model.dart';

class TimeEntryRepositoryImpl
    implements TimeEntryRepository {
  final TimeEntryLocalDataSource
      localDataSource;

  TimeEntryRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<Either<Exception, List<TimeEntry>>>
      getEntries({
    DateTime? startDate,
    DateTime? endDate,
    String? activityId,
  }) async {
    try {
      List<TimeEntryModel> models =
          await localDataSource.getAll();

      // Фильтрация по активности
      if (activityId != null) {
        models = models.where((entry) {
          return entry.activityId ==
              activityId;
        }).toList();
      }

      // Фильтрация по диапазону дат
      if (startDate != null &&
          endDate != null) {
        models = models.where((entry) {
          return !entry.date
                  .isBefore(startDate) &&
              !entry.date.isAfter(endDate);
        }).toList();
      }

      final entities =
          models.map((model) {
        return model.toEntity();
      }).toList();

      return Right(entities);
    } catch (e) {
      return Left(
        Exception(
          'Failed to load time entries: $e',
        ),
      );
    }
  }

    @override
  Future<void> deleteByActivity(
    String activityId,
  ) async {
    await localDataSource.deleteByActivity(
      activityId,
    );
  }

  @override
  Future<Either<Exception, TimeEntry>>
      addEntry(
    TimeEntry entry,
  ) async {
    try {
      final model =
          TimeEntryModel.fromEntity(entry);

      await localDataSource.create(model);

      return Right(entry);
    } catch (e) {
      return Left(
        Exception(
          'Failed to add time entry: $e',
        ),
      );
    }
  }

  @override
  Future<Either<Exception, void>>
      updateEntry(
    TimeEntry entry,
  ) async {
    try {
      final model =
          TimeEntryModel.fromEntity(entry);

      await localDataSource.update(model);

      return const Right(null);
    } catch (e) {
      return Left(
        Exception(
          'Failed to update time entry: $e',
        ),
      );
    }
  }

  @override
  Future<Either<Exception, void>>
      deleteEntry(
    String id,
  ) async {
    try {
      await localDataSource.delete(id);

      return const Right(null);
    } catch (e) {
      return Left(
        Exception(
          'Failed to delete time entry: $e',
        ),
      );
    }
  }

  @override
  Future<Either<Exception, int>>
      getTodayTotal() async {
    try {
      final entries =
          await localDataSource
              .getTodayEntries();

      final total = entries.fold<int>(
        0,
        (sum, entry) =>
            sum + entry.duration,
      );

      return Right(total);
    } catch (e) {
      return Left(
        Exception(
          'Failed to get today total: $e',
        ),
      );
    }
  }
}