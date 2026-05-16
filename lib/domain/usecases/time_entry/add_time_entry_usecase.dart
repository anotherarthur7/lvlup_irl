// lib/domain/usecases/time_entry/add_time_entry_usecase.dart
import 'package:dartz/dartz.dart';
import '../../entities/time_entry.dart';
import '../../repositories/time_entry_repository.dart';

class AddTimeEntryUseCase {
  final TimeEntryRepository repository;

  AddTimeEntryUseCase(this.repository);

  Future<Either<Exception, TimeEntry>> call(TimeEntry entry) {
    return repository.addEntry(entry);
  }
}