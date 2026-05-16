import 'package:hive/hive.dart';

import '../../models/progress_note_model.dart';

class ProgressNoteLocalDataSource {
  Box<ProgressNoteModel>
      get _box =>
          Hive.box<
              ProgressNoteModel>(
            'progress_notes',
          );

  Future<void> addNote(
    ProgressNoteModel note,
  ) async {
    await _box.put(
      note.id,
      note,
    );
  }

  Future<List<
          ProgressNoteModel>>
      getNotes() async {
    return _box.values
        .toList();
  }

  Future<void> deleteNote(
    String id,
  ) async {
    await _box.delete(id);
  }
}