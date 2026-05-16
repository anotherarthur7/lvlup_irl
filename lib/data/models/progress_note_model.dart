import 'package:hive/hive.dart';

import '../../domain/entities/progress_note.dart';

part 'progress_note_model.g.dart';

@HiveType(typeId: 3)
class ProgressNoteModel
    extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String activityId;

  @HiveField(2)
  final String text;

  @HiveField(3)
  final DateTime createdAt;

  ProgressNoteModel({
    required this.id,
    required this.activityId,
    required this.text,
    required this.createdAt,
  });

  factory ProgressNoteModel.fromEntity(
    ProgressNote note,
  ) {
    return ProgressNoteModel(
      id: note.id,
      activityId:
          note.activityId,
      text: note.text,
      createdAt:
          note.createdAt,
    );
  }

  ProgressNote toEntity() {
    return ProgressNote(
      id: id,
      activityId:
          activityId,
      text: text,
      createdAt:
          createdAt,
    );
  }
}