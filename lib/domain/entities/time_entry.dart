import 'package:equatable/equatable.dart';

class TimeEntry extends Equatable {
  final String id;
  final String activityId;
  final int duration; // в минутах
  final DateTime date;
  final String? note;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const TimeEntry({
    required this.id,
    required this.activityId,
    required this.duration,
    required this.date,
    this.note,
    required this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id, activityId, duration, date, note, createdAt, updatedAt
  ];
}