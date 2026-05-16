// lib/presentation/pages/dashboard/dashboard_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/dashboard/dashboard_bloc.dart';

import '../../../domain/entities/activity.dart';
import '../../../domain/entities/time_entry.dart';

import 'widgets/quick_add_grid.dart';
import 'widgets/today_summary.dart';

import '../activity/manage_activities_page.dart';

import '../../blocs/theme/theme_cubit.dart';

class DashboardPage
    extends StatelessWidget {
  const DashboardPage({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: _buildAppBar(
        context,
      ),

      floatingActionButtonLocation:
          FloatingActionButtonLocation
              .centerFloat,

      floatingActionButton: Padding(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 20,
        ),
        child: Row(
          mainAxisAlignment:
              MainAxisAlignment
                  .spaceBetween,
          children: [
            AnimatedOpacity(
              duration:
                  const Duration(
                milliseconds: 200,
              ),
              opacity: 0.82,
              child:
                  FloatingActionButton.extended(
                heroTag:
                    'progress_notes',
                backgroundColor:
                    Theme.of(context)
                        .colorScheme
                        .surface,
                foregroundColor:
                    Theme.of(context)
                        .colorScheme
                        .onSurface,
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/add-progress-note',
                  );
                },
                icon: const Icon(
                  Icons.note_add,
                ),
                label: const Text(
                  'Заметка',
                ),
              ),
            ),

            AnimatedOpacity(
              duration:
                  const Duration(
                milliseconds: 200,
              ),
              opacity: 0.88,
              child:
                  FloatingActionButton.extended(
                heroTag:
                    'add_activity',
                onPressed: () async {
                  await Navigator.pushNamed(
                    context,
                    '/add-activity',
                  );

                  if (context.mounted) {
                    context
                        .read<
                            DashboardBloc>()
                        .add(
                          const LoadDashboardEvent(),
                        );
                  }
                },
                icon: const Icon(
                  Icons.add,
                ),
                label: const Text(
                  'Активность',
                ),
              ),
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: BlocConsumer<
            DashboardBloc,
            DashboardState>(
          listener: (
            context,
            state,
          ) {
            if (state
                is DashboardError) {
              ScaffoldMessenger.of(
                      context)
                  .showSnackBar(
                SnackBar(
                  content: Text(
                    state.message,
                  ),
                  behavior:
                      SnackBarBehavior
                          .floating,
                ),
              );
            }
          },
          builder: (
            context,
            state,
          ) {
            if (state
                    is DashboardInitial ||
                state
                    is DashboardLoading) {
              return const _DashboardLoadingView();
            }

            if (state
                is DashboardLoaded) {
              if (state.activities
                  .isEmpty) {
                return const _EmptyDashboardView();
              }

              return _DashboardContent(
                state: state,
              );
            }

            if (state
                is DashboardError) {
              return _DashboardErrorView(
                message:
                    state.message,
                onRetry: () {
                  context
                      .read<
                          DashboardBloc>()
                      .add(
                        const LoadDashboardEvent(),
                      );
                },
              );
            }

            return const SizedBox
                .shrink();
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
  ) {
    return AppBar(
      title: const Text(
        'LVLUP-IRL',
        style: TextStyle(
          fontWeight:
              FontWeight.w700,
        ),
      ),

      centerTitle: true,
      elevation: 0,

      actions: [
        PopupMenuButton<
            ThemeMode>(
          icon: const Icon(
            Icons
                .palette_outlined,
          ),
          onSelected: (mode) {
            context
                .read<ThemeCubit>()
                .setTheme(mode);
          },
          itemBuilder:
              (context) => [
            const PopupMenuItem(
              value:
                  ThemeMode.light,
              child: Text(
                'Светлая тема',
              ),
            ),

            const PopupMenuItem(
              value:
                  ThemeMode.dark,
              child: Text(
                'Тёмная тема',
              ),
            ),

            const PopupMenuItem(
              value:
                  ThemeMode.system,
              child: Text(
                'Системная',
              ),
            ),
          ],
        ),

        IconButton(
          tooltip:
              'Статистика',
          icon: const Icon(
            Icons
                .bar_chart_rounded,
          ),
          onPressed: () {
            Navigator.pushNamed(
              context,
              '/stats',
            );
          },
        ),

        IconButton(
          tooltip:
              'Активности',
          icon: const Icon(
            Icons.edit_rounded,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    BlocProvider.value(
                  value: context
                      .read<
                          DashboardBloc>(),
                  child:
                      const ManageActivitiesPage(),
                ),
              ),
            );
          },
        ),

        IconButton(
          tooltip:
              'История прогресса',
          icon: const Icon(
            Icons.history,
          ),
          onPressed: () {
            Navigator.pushNamed(
              context,
              '/progress-notes',
            );
          },
        ),
      ],
    );
  }
}

class _DashboardContent
    extends StatelessWidget {
  final DashboardLoaded state;

  const _DashboardContent({
    required this.state,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final Map<String, Activity>
        activitiesMap = {
      for (final activity
          in state.activities)
        activity.id: activity,
    };

    final recentEntries =
        state.todayEntries.reversed
            .take(5)
            .toList();

    return SingleChildScrollView(
      padding:
          const EdgeInsets.only(
        bottom: 120,
      ),
      child: Column(
        children: [
          const SizedBox(
            height: 12,
          ),

          QuickAddGrid(
            activities:
                state.activities,
            onQuickAdd: (
              activity,
              minutes,
            ) {
              final now =
                  DateTime.now();

              final entry =
                  TimeEntry(
                id: now
                    .millisecondsSinceEpoch
                    .toString(),
                activityId:
                    activity.id,
                duration:
                    minutes,
                date: DateTime(
                  now.year,
                  now.month,
                  now.day,
                ),
                createdAt: now,
              );

              context
                  .read<
                      DashboardBloc>()
                  .add(
                    AddTimeEntryEvent(
                      entry,
                    ),
                  );

              ScaffoldMessenger.of(
                      context)
                  .hideCurrentSnackBar();

              ScaffoldMessenger.of(
                      context)
                  .showSnackBar(
                SnackBar(
                  behavior:
                      SnackBarBehavior
                          .floating,
                  duration:
                      const Duration(
                    seconds: 2,
                  ),
                  content: Row(
                    children: [
                      Text(
                        activity.icon,
                        style:
                            const TextStyle(
                          fontSize: 20,
                        ),
                      ),

                      const SizedBox(
                        width: 12,
                      ),

                      Expanded(
                        child: Text(
                          '+$minutes мин • ${activity.name}',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          Padding(
            padding:
                const EdgeInsets.only(
              top: 12,
            ),
            child: TodaySummary(
              entries:
                  recentEntries,
              totalMinutes:
                  state.todayTotal,
              activitiesMap:
                  activitiesMap,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDashboardView
    extends StatelessWidget {
  const _EmptyDashboardView();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(
          32,
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment
                  .center,
          children: [
            const Text(
              '🚀',
              style: TextStyle(
                fontSize: 72,
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            const Text(
              'У тебя пока нет активностей',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            const Text(
              'Создай первую активность\nи начни отслеживать прогресс',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color:
                    Colors.grey,
              ),
            ),

            const SizedBox(
              height: 32,
            ),

            ElevatedButton.icon(
              onPressed:
                  () async {
                await Navigator.pushNamed(
                  context,
                  '/add-activity',
                );

                if (context
                    .mounted) {
                  context
                      .read<
                          DashboardBloc>()
                      .add(
                        const LoadDashboardEvent(),
                      );
                }
              },
              icon: const Icon(
                Icons.add,
              ),
              label: const Text(
                'Создать активность',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardLoadingView
    extends StatelessWidget {
  const _DashboardLoadingView();

  @override
  Widget build(
    BuildContext context,
  ) {
    return const Center(
      child:
          CircularProgressIndicator(),
    );
  }
}

class _DashboardErrorView
    extends StatelessWidget {
  final String message;

  final VoidCallback onRetry;

  const _DashboardErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(
          24,
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment
                  .center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 52,
            ),

            const SizedBox(
              height: 16,
            ),

            Text(
              message,
              textAlign:
                  TextAlign.center,
            ),

            const SizedBox(
              height: 20,
            ),

            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(
                Icons.refresh,
              ),
              label: const Text(
                'Повторить',
              ),
            ),
          ],
        ),
      ),
    );
  }
}