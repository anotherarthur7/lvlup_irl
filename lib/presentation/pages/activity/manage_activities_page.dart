// lib/presentation/pages/activity/manage_activities_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/dashboard/dashboard_bloc.dart';

import '../../../domain/entities/activity.dart';

import '../dashboard/widgets/edit_activity_sheet.dart';

class ManageActivitiesPage
    extends StatelessWidget {
  const ManageActivitiesPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Мои активности',
        ),
        centerTitle: true,
      ),

      body: BlocBuilder<
          DashboardBloc,
          DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading ||
              state
                  is DashboardInitial) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          if (state is DashboardError) {
            return Center(
              child: Padding(
                padding:
                    const EdgeInsets.all(
                  24,
                ),
                child: Text(
                  state.message,
                  textAlign:
                      TextAlign.center,
                ),
              ),
            );
          }

          if (state is DashboardLoaded) {
            if (state.activities
                .isEmpty) {
              return const _EmptyView();
            }

            return ListView.separated(
              padding:
                  const EdgeInsets.all(
                16,
              ),
              itemCount:
                  state.activities.length,
              separatorBuilder:
                  (_, __) =>
                      const SizedBox(
                height: 12,
              ),
              itemBuilder:
                  (context, index) {
                final activity =
                    state.activities[
                        index];

                return _ActivityCard(
                  activity: activity,
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ActivityCard
    extends StatelessWidget {
  final Activity activity;

  const _ActivityCard({
    required this.activity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Theme.of(context)
            .cardColor,

        borderRadius:
            BorderRadius.circular(
          20,
        ),

        border: Border.all(
          color: Colors.white12,
        ),
      ),

      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,

            alignment: Alignment.center,

            decoration: BoxDecoration(
              color: Color(
                activity.color,
              ).withValues(
                alpha: 0.18,
              ),
              borderRadius:
                  BorderRadius.circular(
                16,
              ),
            ),

            child: Text(
              activity.icon,
              style:
                  const TextStyle(
                fontSize: 28,
              ),
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  activity.name,
                  style:
                      const TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight
                            .w700,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  'ID: ${activity.id}',
                  overflow:
                      TextOverflow
                          .ellipsis,
                  style:
                      TextStyle(
                    fontSize: 12,
                    color: Colors
                        .grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value ==
                  'edit') {
                await showModalBottomSheet(
                  context: context,
                  isScrollControlled:
                      true,
                  backgroundColor:
                      Colors.transparent,
                  builder: (_) {
                    return BlocProvider
                        .value(
                      value: context
                          .read<
                              DashboardBloc>(),
                      child:
                          EditActivitySheet(
                        activity:
                            activity,

                        onSave:
                            (
                          updatedActivity,
                        ) {
                          context
                              .read<
                                  DashboardBloc>()
                              .add(
                                UpdateActivityEvent(
                                  updatedActivity,
                                ),
                              );
                        },

                        onDelete:
                            () {
                          context
                              .read<
                                  DashboardBloc>()
                              .add(
                                DeleteActivityEvent(
                                  activity.id,
                                ),
                              );
                        },
                      ),
                    );
                  },
                );
              }

              if (value ==
                  'delete') {
                final confirmed =
                    await _showDeleteDialog(
                  context,
                );

                if (confirmed ==
                    true) {
                  if (context.mounted) {
                    context
                        .read<
                            DashboardBloc>()
                        .add(
                          DeleteActivityEvent(
                            activity.id,
                          ),
                        );
                  }
                }
              }
            },
            itemBuilder:
                (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(
                      Icons.edit,
                    ),

                    SizedBox(width: 8),

                    Text(
                      'Редактировать',
                    ),
                  ],
                ),
              ),

              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),

                    SizedBox(width: 8),

                    Text(
                      'Удалить',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<bool?> _showDeleteDialog(
    BuildContext context,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Удалить активность?',
          ),

          content: const Text(
            'Это действие нельзя отменить.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                'Отмена',
              ),
            ),

            FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },

              style:
                  FilledButton.styleFrom(
                backgroundColor:
                    Colors.red,
              ),

              child: const Text(
                'Удалить',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyView
    extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Активностей пока нет',
      ),
    );
  }
}