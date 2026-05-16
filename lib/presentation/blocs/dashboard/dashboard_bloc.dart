// lib/presentation/blocs/dashboard/dashboard_bloc.dart

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/activity.dart';
import '../../../domain/entities/time_entry.dart';
import '../../../domain/entities/progress_note.dart';

import '../../../domain/repositories/activity_repository.dart';
import '../../../domain/repositories/time_entry_repository.dart';
import '../../../domain/repositories/progress_note_repository.dart';

// ============================================================================
// EVENTS
// ============================================================================

abstract class DashboardEvent
    extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

class LoadDashboardEvent
    extends DashboardEvent {
  const LoadDashboardEvent();
}

class RefreshDashboardEvent
    extends DashboardEvent {
  const RefreshDashboardEvent();
}

class AddTimeEntryEvent
    extends DashboardEvent {
  final TimeEntry entry;

  const AddTimeEntryEvent(
    this.entry,
  );

  @override
  List<Object?> get props => [
        entry,
      ];
}

class DeleteTimeEntryEvent
    extends DashboardEvent {
  final String entryId;

  const DeleteTimeEntryEvent(
    this.entryId,
  );

  @override
  List<Object?> get props => [
        entryId,
      ];
}

class CreateActivityEvent
    extends DashboardEvent {
  final Activity activity;

  const CreateActivityEvent(
    this.activity,
  );

  @override
  List<Object?> get props => [
        activity,
      ];
}

class UpdateActivityEvent
    extends DashboardEvent {
  final Activity activity;

  const UpdateActivityEvent(
    this.activity,
  );

  @override
  List<Object?> get props => [
        activity,
      ];
}

class DeleteActivityEvent
    extends DashboardEvent {
  final String activityId;

  const DeleteActivityEvent(
    this.activityId,
  );

  @override
  List<Object?> get props => [
        activityId,
      ];
}

class AddProgressNoteEvent
    extends DashboardEvent {
  final ProgressNote note;

  const AddProgressNoteEvent(
    this.note,
  );

  @override
  List<Object?> get props => [
        note,
      ];
}

class DeleteProgressNoteEvent
    extends DashboardEvent {
  final String noteId;

  const DeleteProgressNoteEvent(
    this.noteId,
  );

  @override
  List<Object?> get props => [
        noteId,
      ];
}

// ============================================================================
// STATES
// ============================================================================

abstract class DashboardState
    extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial
    extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading
    extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded
    extends DashboardState {
  final List<Activity>
      activities;

  final List<TimeEntry>
      todayEntries;

  final List<ProgressNote>
      progressNotes;

  final int todayTotal;

  const DashboardLoaded({
    required this.activities,
    required this.todayEntries,
    required this.progressNotes,
    required this.todayTotal,
  });

  @override
  List<Object?> get props => [
        activities,
        todayEntries,
        progressNotes,
        todayTotal,
      ];
}

class DashboardError
    extends DashboardState {
  final String message;

  const DashboardError(
    this.message,
  );

  @override
  List<Object?> get props => [
        message,
      ];
}

// ============================================================================
// BLOC
// ============================================================================

class DashboardBloc extends Bloc<
    DashboardEvent,
    DashboardState> {
  final ActivityRepository
      activityRepository;

  final TimeEntryRepository
      timeEntryRepository;

  final ProgressNoteRepository
      progressNoteRepository;

  DashboardBloc({
    required this.activityRepository,
    required this.timeEntryRepository,
    required this.progressNoteRepository,
  }) : super(
          const DashboardInitial(),
        ) {
    on<LoadDashboardEvent>(
      _onLoadDashboard,
    );

    on<RefreshDashboardEvent>(
      _onRefreshDashboard,
    );

    on<AddTimeEntryEvent>(
      _onAddTimeEntry,
    );

    on<DeleteTimeEntryEvent>(
      _onDeleteTimeEntry,
    );

    on<CreateActivityEvent>(
      _onCreateActivity,
    );

    on<UpdateActivityEvent>(
      _onUpdateActivity,
    );

    on<DeleteActivityEvent>(
      _onDeleteActivity,
    );

    on<AddProgressNoteEvent>(
      _onAddProgressNote,
    );

    on<DeleteProgressNoteEvent>(
  _onDeleteProgressNote,
);
  }

  // ==========================================================================
  // LOAD
  // ==========================================================================

  Future<void>
      _onLoadDashboard(
    LoadDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    emit(
      const DashboardLoading(),
    );

    await _loadDashboardData(
      emit,
    );
  }

  Future<void>
      _onRefreshDashboard(
    RefreshDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    await _loadDashboardData(
      emit,
    );
  }

  // ==========================================================================
  // TIME ENTRIES
  // ==========================================================================

  Future<void> _onAddTimeEntry(
    AddTimeEntryEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      await timeEntryRepository
          .addEntry(
        event.entry,
      );

      await _loadDashboardData(
        emit,
      );
    } catch (e) {
      emit(
        DashboardError(
          'Failed to add entry: $e',
        ),
      );
    }
  }

  

  Future<void>
      _onDeleteTimeEntry(
    DeleteTimeEntryEvent event,
    Emitter<DashboardState> emit,
  ) async {
    final result =
        await timeEntryRepository
            .deleteEntry(
      event.entryId,
    );

    result.fold(
      (failure) {
        emit(
          DashboardError(
            failure.toString(),
          ),
        );
      },
      (_) async {
        await _loadDashboardData(
          emit,
        );
      },
    );
  }

  // ==========================================================================
  // ACTIVITIES
  // ==========================================================================

  Future<void>
      _onCreateActivity(
    CreateActivityEvent event,
    Emitter<DashboardState> emit,
  ) async {
    final result =
        await activityRepository
            .addActivity(
      event.activity,
    );

    result.fold(
      (failure) {
        emit(
          DashboardError(
            failure.toString(),
          ),
        );
      },
      (_) async {
        await _loadDashboardData(
          emit,
        );
      },
    );
  }

  Future<void>
      _onUpdateActivity(
    UpdateActivityEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      await activityRepository.update(
        event.activity,
      );

      await _loadDashboardData(
        emit,
      );
    } catch (e) {
      emit(
        DashboardError(
          'Failed to update activity: $e',
        ),
      );
    }
  }

  Future<void>
      _onDeleteActivity(
    DeleteActivityEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      await timeEntryRepository
          .deleteByActivity(
        event.activityId,
      );

      await progressNoteRepository
          .deleteByActivity(
        event.activityId,
      );

      await activityRepository
          .delete(
        event.activityId,
      );

      await _loadDashboardData(
        emit,
      );
    } catch (e) {
      emit(
        DashboardError(
          'Failed to delete activity: $e',
        ),
      );
    }
  }

  // ==========================================================================
  // PROGRESS NOTES
  // ==========================================================================

  Future<void>
    _onDeleteProgressNote(
  DeleteProgressNoteEvent event,
  Emitter<DashboardState> emit,
) async {
  try {
    await progressNoteRepository
        .deleteNote(
      event.noteId,
    );

    await _loadDashboardData(
      emit,
    );
  } catch (e) {
    emit(
      DashboardError(
        'Failed to delete note: $e',
      ),
    );
  }
}

  Future<void>
      _onAddProgressNote(
    AddProgressNoteEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      await progressNoteRepository
          .addNote(
        event.note,
      );

      await _loadDashboardData(
        emit,
      );
    } catch (e) {
      emit(
        DashboardError(
          'Failed to add progress note: $e',
        ),
      );
    }
  }

  // ==========================================================================
  // SHARED LOADER
  // ==========================================================================

Future<void>
    _loadDashboardData(
  Emitter<DashboardState> emit,
) async {
  try {
    final activitiesResult =
        await activityRepository
            .getActivities();

    final entriesResult =
        await timeEntryRepository
            .getEntries();

    final notes =
        await progressNoteRepository
            .getNotes();

    final todayTotalResult =
        await timeEntryRepository
            .getTodayTotal();

    activitiesResult.fold(
      (failure) {
        emit(
          DashboardError(
            failure.toString(),
          ),
        );
      },
      (activities) {
        entriesResult.fold(
          (failure) {
            emit(
              DashboardError(
                failure.toString(),
              ),
            );
          },
          (entries) {
            todayTotalResult.fold(
              (failure) {
                emit(
                  DashboardError(
                    failure.toString(),
                  ),
                );
              },
              (todayTotal) {
                emit(
                  DashboardLoaded(
                    activities:
                        activities,
                    todayEntries:
                        entries,
                    progressNotes:
                        notes,
                    todayTotal:
                        todayTotal,
                  ),
                );
              },
            );
          },
        );
      },
    );
  } catch (e) {
    emit(
      DashboardError(
        'Failed to load dashboard: $e',
      ),
    );
  }
}
}
