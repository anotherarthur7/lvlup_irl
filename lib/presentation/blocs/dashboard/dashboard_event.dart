import 'package:equatable/equatable.dart';

import '../../../domain/entities/activity.dart';
import '../../../domain/entities/time_entry.dart';
import '../../../domain/entities/progress_note.dart';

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

class AddTimeEntryEvent
    extends DashboardEvent {
  final TimeEntry entry;

  const AddTimeEntryEvent(
    this.entry,
  );

  @override
  List<Object?> get props => [entry];
}

class UpdateActivityEvent
    extends DashboardEvent {
  final Activity activity;

  const UpdateActivityEvent(
    this.activity,
  );

  @override
  List<Object?> get props => [activity];
}

class DeleteActivityEvent
    extends DashboardEvent {
  final String activityId;

  const DeleteActivityEvent(
    this.activityId,
  );

  @override
  List<Object?> get props => [activityId];
}

class AddProgressNoteEvent
    extends DashboardEvent {
  final ProgressNote note;

  const AddProgressNoteEvent(
    this.note,
  );

  @override
  List<Object> get props => [
        note,
      ];
}