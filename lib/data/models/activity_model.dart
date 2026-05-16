import 'package:hive/hive.dart';
import '../../domain/entities/activity.dart';

part 'activity_model.g.dart';

@HiveType(typeId: 0)
class ActivityModel {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final String icon;
  
  @HiveField(3)
  final int color;
  
  @HiveField(4)
  final DateTime createdAt;
  
  @HiveField(5)
  final bool isActive;

  ActivityModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.createdAt,
    this.isActive = true,
  });

  Activity toEntity() {
    return Activity(
      id: id,
      name: name,
      icon: icon,
      color: color,
      createdAt: createdAt,
      isActive: isActive,
    );
  }

  factory ActivityModel.fromEntity(Activity activity) {
    return ActivityModel(
      id: activity.id,
      name: activity.name,
      icon: activity.icon,
      color: activity.color,
      createdAt: activity.createdAt,
      isActive: activity.isActive,
    );
  }
}