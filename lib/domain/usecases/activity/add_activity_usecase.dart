// lib/domain/usecases/activity/add_activity_usecase.dart
import 'package:dartz/dartz.dart';
import '../../entities/activity.dart';
import '../../repositories/activity_repository.dart';

class AddActivityUseCase {
  final ActivityRepository repository;

  AddActivityUseCase(this.repository);

  Future<Either<Exception, Activity>> call(Activity activity) {
    return repository.addActivity(activity);
  }
}