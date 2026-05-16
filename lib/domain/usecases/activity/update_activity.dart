import '../../entities/activity.dart';
import '../../repositories/activity_repository.dart';

class UpdateActivity {
  final ActivityRepository repository;

  UpdateActivity(this.repository);

  Future<void> call(
    Activity activity,
  ) async {
    await repository.update(
      activity,
    );
  }
}