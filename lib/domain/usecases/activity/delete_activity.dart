import '../../repositories/activity_repository.dart';

class DeleteActivity {
  final ActivityRepository repository;

  DeleteActivity(this.repository);

  Future<void> call(
    String id,
  ) async {
    await repository.delete(id);
  }
}