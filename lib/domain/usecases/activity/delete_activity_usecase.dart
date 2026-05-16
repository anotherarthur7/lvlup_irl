// lib/domain/usecases/activity/delete_activity_usecase.dart
import 'package:dartz/dartz.dart';
import '../../repositories/activity_repository.dart';

class DeleteActivityUseCase {
  final ActivityRepository repository;

  DeleteActivityUseCase(this.repository);

  Future<Either<Exception, void>> call(String id) {
    return repository.deleteActivity(id);
  }
}