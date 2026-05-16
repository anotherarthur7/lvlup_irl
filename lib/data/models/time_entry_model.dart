import 'package:hive/hive.dart';
import '../../domain/entities/time_entry.dart';

part 'time_entry_model.g.dart';

@HiveType(typeId: 1)
class TimeEntryModel {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String activityId;
  
  @HiveField(2)
  final int duration;
  
  @HiveField(3)
  final DateTime date;
  
  @HiveField(4)
  final String? note;
  
  @HiveField(5)
  final DateTime createdAt;
  
  @HiveField(6)
  final DateTime? updatedAt;

  TimeEntryModel({
    required this.id,
    required this.activityId,
    required this.duration,
    required this.date,
    this.note,
    required this.createdAt,
    this.updatedAt,
  });

  TimeEntry toEntity() {
    return TimeEntry(
      id: id,
      activityId: activityId,
      duration: duration,
      date: date,
      note: note,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory TimeEntryModel.fromEntity(TimeEntry entry) {
    return TimeEntryModel(
      id: entry.id,
      activityId: entry.activityId,
      duration: entry.duration,
      date: entry.date,
      note: entry.note,
      createdAt: entry.createdAt,
      updatedAt: entry.updatedAt,
    );
  }
}