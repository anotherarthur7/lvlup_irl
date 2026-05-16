import 'package:dartz/dartz.dart';
import '../../entities/activity.dart';
import '../../repositories/activity_repository.dart';

class GetActivitiesUseCase {
  final ActivityRepository repository;

  GetActivitiesUseCase(this.repository);

  Future<Either<Exception, List<Activity>>> call() {
    return repository.getActivities();
  }
}