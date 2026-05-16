import '../entities/progress_note.dart';

abstract class ProgressNoteRepository {
  Future<void> addNote(
    ProgressNote note,
  );

  Future<List<ProgressNote>>
      getNotes();

  Future<void> deleteNote(
    String id,
  );
  Future<void> deleteByActivity(
  String activityId,
);
}