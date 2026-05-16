import '../../domain/entities/progress_note.dart';

import '../../domain/repositories/progress_note_repository.dart';

import '../datasources/local/progress_note_local_datasource.dart';

import '../models/progress_note_model.dart';

class ProgressNoteRepositoryImpl
    implements
        ProgressNoteRepository {
  final ProgressNoteLocalDataSource
      localDataSource;

  ProgressNoteRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<void> addNote(
    ProgressNote note,
  ) async {
    await localDataSource
        .addNote(
      ProgressNoteModel
          .fromEntity(note),
    );
  }

  @override
  Future<List<ProgressNote>>
      getNotes() async {
    final models =
        await localDataSource
            .getNotes();

    return models
        .map(
          (e) => e.toEntity(),
        )
        .toList();
  }

  @override
Future<void> deleteByActivity(
  String activityId,
) async {
  final notes =
      await localDataSource
          .getNotes();

  final filtered =
      notes.where(
    (note) {
      return note.activityId ==
          activityId;
    },
  );

  for (final note in filtered) {
    await localDataSource
        .deleteNote(
      note.id,
    );
  }
}

  @override
  Future<void> deleteNote(
    String id,
  ) async {
    await localDataSource
        .deleteNote(id);
  }
}