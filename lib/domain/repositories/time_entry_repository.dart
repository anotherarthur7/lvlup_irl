import 'package:dartz/dartz.dart';
import '../entities/time_entry.dart';

abstract class TimeEntryRepository {
  Future<Either<Exception, List<TimeEntry>>> getEntries({
    DateTime? startDate,
    DateTime? endDate,
    String? activityId,
  });

  Future<void> deleteByActivity(
  String activityId,
);
  
  Future<Either<Exception, TimeEntry>> addEntry(TimeEntry entry);
  Future<Either<Exception, void>> updateEntry(TimeEntry entry);
  Future<Either<Exception, void>> deleteEntry(String id);
  
  Future<Either<Exception, int>> getTodayTotal();
}