import 'package:dartz/dartz.dart';
import '../entities/activity.dart';

abstract class ActivityRepository {
  Future<Either<Exception, List<Activity>>> getActivities();
  Future<Either<Exception, Activity>> addActivity(Activity activity);
  Future<Either<Exception, void>> updateActivity(Activity activity);
  Future<Either<Exception, void>> deleteActivity(String id);

  Future<void> update(
  Activity activity,
);

Future<void> delete(
  String id,
);

}