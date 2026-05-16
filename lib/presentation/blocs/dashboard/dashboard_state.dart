// lib/presentation/blocs/dashboard/dashboard_state.dart

import 'package:equatable/equatable.dart';

import '../../../domain/entities/activity.dart';
import '../../../domain/entities/time_entry.dart';

abstract class DashboardState
    extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial
    extends DashboardState {}

class DashboardLoading
    extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded
    extends DashboardState {
  final List<Activity> activities;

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

class DashboardError
    extends DashboardState {
  final String message;

  const DashboardError(
    this.message,
  );

  @override
  List<Object?> get props => [message];
}