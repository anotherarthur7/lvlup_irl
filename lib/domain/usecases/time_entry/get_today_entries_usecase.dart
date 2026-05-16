import 'package:dartz/dartz.dart';
import '../../entities/time_entry.dart';
import '../../repositories/time_entry_repository.dart';

class GetTodayEntriesUseCase {
  final TimeEntryRepository repository;

  GetTodayEntriesUseCase(this.repository);

  Future<Either<Exception, List<TimeEntry>>> call() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    
    return repository.getEntries(
      startDate: startOfDay,
      endDate: endOfDay,
    );
  }
}