// ============================================================================
// Файл: lib/presentation/blocs/dashboard/dashboard_bloc.dart
// Назначение: BLoC для dashboard экрана
// ============================================================================

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/activity.dart';
import '../../../domain/entities/time_entry.dart';

import '../../../domain/repositories/activity_repository.dart';
import '../../../domain/repositories/time_entry_repository.dart';

// ============================================================================
// EVENTS
// ============================================================================

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

class LoadDashboardEvent extends DashboardEvent {
  const LoadDashboardEvent();
}

class RefreshDashboardEvent extends DashboardEvent {
  const RefreshDashboardEvent();
}

class AddTimeEntryEvent extends DashboardEvent {
  final TimeEntry entry;

  const AddTimeEntryEvent(this.entry);

  @override
  List<Object?> get props => [entry];
}

class DeleteTimeEntryEvent extends DashboardEvent {
  final String entryId;

  const DeleteTimeEntryEvent(this.entryId);

  @override
  List<Object?> get props => [entryId];
}

class CreateActivityEvent extends DashboardEvent {
  final Activity activity;

  const CreateActivityEvent(this.activity);

  @override
  List<Object?> get props => [activity];
}

class UpdateActivityEvent extends DashboardEvent {
  final Activity activity;

  const UpdateActivityEvent(this.activity);

  @override
  List<Object?> get props => [activity];
}

class DeleteActivityEvent extends DashboardEvent {
  final String activityId;

  const DeleteActivityEvent(this.activityId);

  @override
  List<Object?> get props => [activityId];
}

// ============================================================================
// STATES
// ============================================================================

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  final List<Activity> activities;

  /// renamed from "entries"
  /// this matches your tests now
  final List<TimeEntry> todayEntries;

  final int todayTotal;

  const DashboardLoaded({
    required this.activities,
    required this.todayEntries,
    required this.todayTotal,
  });

  @override
  List<Object?> get props => [
        activities,
        todayEntries,
        todayTotal,
      ];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}

// ============================================================================
// BLOC
// ============================================================================

class DashboardBloc
    extends Bloc<DashboardEvent, DashboardState> {
  final ActivityRepository activityRepository;

  final TimeEntryRepository timeEntryRepository;

  DashboardBloc({
    required this.activityRepository,
    required this.timeEntryRepository,
  }) : super(const DashboardInitial()) {
    on<LoadDashboardEvent>(
      _onLoadDashboard,
    );

    on<RefreshDashboardEvent>(
      _onRefreshDashboard,
    );

    on<AddTimeEntryEvent>(
      _onAddTimeEntry,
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

    on<DeleteTimeEntryEvent>(
      _onDeleteTimeEntry,
    );
  }

  // ==========================================================================
  // LOAD DASHBOARD
  // ==========================================================================

  Future<void> _onLoadDashboard(
    LoadDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());

    await _loadDashboardData(emit);
  }

  // ==========================================================================
  // REFRESH DASHBOARD
  // ==========================================================================

  Future<void> _onRefreshDashboard(
    RefreshDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    await _loadDashboardData(emit);
  }

  // ==========================================================================
  // ADD TIME ENTRY
  // ==========================================================================

  Future<void> _onAddTimeEntry(
    AddTimeEntryEvent event,
    Emitter<DashboardState> emit,
  ) async {
    final result =
        await timeEntryRepository.addEntry(
      event.entry,
    );

    await result.fold(
      (failure) async {
        emit(
          DashboardError(
            failure.toString(),
          ),
        );
      },
      (_) async {
        await _loadDashboardData(emit);
      },
    );
  }

  // ==========================================================================
  // DELETE TIME ENTRY
  // ==========================================================================

  Future<void> _onDeleteTimeEntry(
    DeleteTimeEntryEvent event,
    Emitter<DashboardState> emit,
  ) async {
    final result =
        await timeEntryRepository.deleteEntry(
      event.entryId,
    );

    await result.fold(
      (failure) async {
        emit(
          DashboardError(
            failure.toString(),
          ),
        );
      },
      (_) async {
        await _loadDashboardData(emit);
      },
    );
  }

  // ==========================================================================
  // CREATE ACTIVITY
  // ==========================================================================

  Future<void> _onCreateActivity(
    CreateActivityEvent event,
    Emitter<DashboardState> emit,
  ) async {
    final result =
        await activityRepository.addActivity(
      event.activity,
    );

    await result.fold(
      (failure) async {
        emit(
          DashboardError(
            failure.toString(),
          ),
        );
      },
      (_) async {
        await _loadDashboardData(emit);
      },
    );
  }

  // ==========================================================================
  // UPDATE ACTIVITY
  // ==========================================================================

  Future<void> _onUpdateActivity(
    UpdateActivityEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      await activityRepository.update(
        event.activity,
      );

      await _loadDashboardData(emit);
    } catch (e) {
      emit(
        DashboardError(
          'Failed to update activity: $e',
        ),
      );
    }
  }

  // ==========================================================================
  // DELETE ACTIVITY
  // ==========================================================================

  Future<void> _onDeleteActivity(
    DeleteActivityEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      await timeEntryRepository
          .deleteByActivity(
        event.activityId,
      );

      await activityRepository.delete(
        event.activityId,
      );

      await _loadDashboardData(emit);
    } catch (e) {
      emit(
        DashboardError(
          'Failed to delete activity: $e',
        ),
      );
    }
  }

  // ==========================================================================
  // SHARED LOADER
  // ==========================================================================

  Future<void> _loadDashboardData(
    Emitter<DashboardState> emit,
  ) async {
    try {
      final activitiesResult =
          await activityRepository.getActivities();

      final entriesResult =
          await timeEntryRepository.getEntries();

      final todayTotalResult =
          await timeEntryRepository.getTodayTotal();

      await activitiesResult.fold(
        (failure) async {
          emit(
            DashboardError(
              failure.toString(),
            ),
          );
        },
        (activities) async {
          await entriesResult.fold(
            (failure) async {
              emit(
                DashboardError(
                  failure.toString(),
                ),
              );
            },
            (entries) async {
              await todayTotalResult.fold(
                (failure) async {
                  emit(
                    DashboardError(
                      failure.toString(),
                    ),
                  );
                },
                (todayTotal) async {
                  emit(
                    DashboardLoaded(
                      activities: activities,
                      todayEntries: entries,
                      todayTotal: todayTotal,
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