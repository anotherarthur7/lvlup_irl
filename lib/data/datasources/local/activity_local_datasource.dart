import 'package:hive/hive.dart';

import '../../models/activity_model.dart';

class ActivityLocalDataSource {
  static const String boxName =
      'activities';

  Future<Box<ActivityModel>>
      getBox() async {
    if (Hive.isBoxOpen(boxName)) {
      return Hive.box<ActivityModel>(
        boxName,
      );
    }

    return await Hive.openBox<
        ActivityModel>(
      boxName,
    );
  }

  Future<List<ActivityModel>>
      getAll() async {
    try {
      final box = await getBox();

      return box.values.toList();
    } catch (e) {
      throw Exception(
        'Failed to get activities: $e',
      );
    }
  }

  Future<ActivityModel> create(
    ActivityModel activity,
  ) async {
    try {
      final box = await getBox();

      await box.put(
        activity.id,
        activity,
      );

      return activity;
    } catch (e) {
      throw Exception(
        'Failed to create activity: $e',
      );
    }
  }

  Future<void> update(
    ActivityModel activity,
  ) async {
    try {
      final box = await getBox();

      await box.put(
        activity.id,
        activity,
      );
    } catch (e) {
      throw Exception(
        'Failed to update activity: $e',
      );
    }
  }

  Future<void> delete(
    String id,
  ) async {
    try {
      final box = await getBox();

      await box.delete(id);
    } catch (e) {
      throw Exception(
        'Failed to delete activity: $e',
      );
    }
  }
}