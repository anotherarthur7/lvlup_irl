// lib/presentation/pages/progress/progress_notes_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../domain/entities/progress_note.dart';

import '../../blocs/dashboard/dashboard_bloc.dart';

class ProgressNotesPage
    extends StatefulWidget {
  const ProgressNotesPage({
    super.key,
  });

  @override
  State<ProgressNotesPage>
      createState() =>
          _ProgressNotesPageState();
}

class _ProgressNotesPageState
    extends State<
        ProgressNotesPage> {
  static const int
      _notesPerPage = 100;

  String? _selectedActivityId;

  int _page = 0;

  @override
  Widget build(
    BuildContext context,
  ) {
    final state =
        context
            .watch<DashboardBloc>()
            .state;

    if (state
        is! DashboardLoaded) {
      return const Scaffold(
        body: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    final activities =
        state.activities;

    final activitiesMap = {
      for (final activity
          in activities)
        activity.id: activity,
    };

    List<ProgressNote> notes =
        List.from(
      state.progressNotes,
    );

    if (_selectedActivityId !=
        null) {
      notes =
          notes.where(
        (note) {
          return note
                  .activityId ==
              _selectedActivityId;
        },
      ).toList();
    }

    notes.sort(
      (
        a,
        b,
      ) =>
          b.createdAt.compareTo(
        a.createdAt,
      ),
    );

    final totalPages =
        (notes.length /
                _notesPerPage)
            .ceil();

    final start =
        _page * _notesPerPage;

    final end =
        (start +
                _notesPerPage)
            .clamp(
      0,
      notes.length,
    );

    final visibleNotes =
        notes.sublist(
      start,
      end,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Прогресс',
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.all(
              16,
            ),
            child:
                DropdownButtonFormField<
                    String>(
              value:
                  _selectedActivityId,
              decoration:
                  const InputDecoration(
                labelText:
                    'Фильтр',
                border:
                    OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<
                    String>(
                  value: null,
                  child: Text(
                    'Все активности',
                  ),
                ),

                ...activities.map(
                  (
                    activity,
                  ) {
                    return DropdownMenuItem<
                        String>(
                      value:
                          activity.id,
                      child: Text(
                        '${activity.icon} ${activity.name}',
                      ),
                    );
                  },
                ),
              ],
              onChanged: (
                value,
              ) {
                setState(() {
                  _selectedActivityId =
                      value;

                  _page = 0;
                });
              },
            ),
          ),

          Expanded(
            child:
                visibleNotes.isEmpty
                    ? const Center(
                        child: Text(
                          'Нет заметок',
                        ),
                      )
                    : ListView.builder(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal:
                              16,
                        ),
                        itemCount:
                            visibleNotes
                                .length,
                        itemBuilder:
                            (
                          context,
                          index,
                        ) {
                          final note =
                              visibleNotes[
                                  index];

                          final activity =
                              activitiesMap[
                                  note
                                      .activityId];

                          return Container(
                            margin:
                                const EdgeInsets.only(
                              bottom:
                                  14,
                            ),
                            padding:
                                const EdgeInsets.all(
                              16,
                            ),
                            decoration:
                                BoxDecoration(
                              color:
                                  Theme.of(
                                context,
                              ).cardColor,
                              borderRadius:
                                  BorderRadius.circular(
                                18,
                              ),
                            ),
                            child:
                                Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                              children: [
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                  children: [
                                    Text(
                                      activity
                                              ?.icon ??
                                          '📝',
                                      style:
                                          const TextStyle(
                                        fontSize:
                                            28,
                                      ),
                                    ),

                                    const SizedBox(
                                      width:
                                          12,
                                    ),

                                    Expanded(
                                      child:
                                          Text(
                                        note
                                            .text,
                                        style:
                                            const TextStyle(
                                          fontSize:
                                              16,
                                          fontWeight:
                                              FontWeight.w600,
                                          height:
                                              1.4,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(
                                      width:
                                          8,
                                    ),

                                    IconButton(
                                      tooltip:
                                          'Удалить',
                                      icon:
                                          Icon(
                                        Icons
                                            .delete_outline,
                                        color:
                                            Colors.red[
                                                400],
                                      ),
                                      onPressed:
                                          () async {
                                        final confirmed =
                                            await showDialog<bool>(
                                          context:
                                              context,
                                          builder:
                                              (
                                            context,
                                          ) {
                                            return AlertDialog(
                                              title:
                                                  const Text(
                                                'Удалить заметку?',
                                              ),
                                              content:
                                                  const Text(
                                                'Это действие нельзя отменить.',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed:
                                                      () {
                                                    Navigator.pop(
                                                      context,
                                                      false,
                                                    );
                                                  },
                                                  child:
                                                      const Text(
                                                    'Отмена',
                                                  ),
                                                ),

                                                FilledButton(
                                                  onPressed:
                                                      () {
                                                    Navigator.pop(
                                                      context,
                                                      true,
                                                    );
                                                  },
                                                  child:
                                                      const Text(
                                                    'Удалить',
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        );

                                        if (confirmed ==
                                                true &&
                                            context
                                                .mounted) {
                                          context
                                              .read<
                                                  DashboardBloc>()
                                              .add(
                                                DeleteProgressNoteEvent(
                                                  note.id,
                                                ),
                                              );
                                        }
                                      },
                                    ),
                                  ],
                                ),

                                const SizedBox(
                                  height:
                                      14,
                                ),

                                Row(
                                  children: [
                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                        horizontal:
                                            10,
                                        vertical:
                                            4,
                                      ),
                                      decoration:
                                          BoxDecoration(
                                        color:
                                            Colors.grey.withValues(
                                          alpha:
                                              0.12,
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child:
                                          Text(
                                        activity ==
                                                null
                                            ? 'Удалённая активность'
                                            : '${activity.icon} ${activity.name}',
                                        style:
                                            TextStyle(
                                          fontSize:
                                              12,
                                          color:
                                              Colors.grey[
                                                  700],
                                          fontWeight:
                                              FontWeight.w500,
                                        ),
                                      ),
                                    ),

                                    const Spacer(),

                                    Text(
                                      DateFormat(
                                        'dd.MM.yyyy HH:mm',
                                      ).format(
                                        note
                                            .createdAt,
                                      ),
                                      style:
                                          TextStyle(
                                        color:
                                            Colors.grey[
                                                600],
                                        fontSize:
                                            12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),

          if (totalPages > 1)
            Padding(
              padding:
                  const EdgeInsets.all(
                16,
              ),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed:
                        _page == 0
                            ? null
                            : () {
                                setState(
                                  () {
                                    _page--;
                                  },
                                );
                              },
                    child: const Text(
                      'Назад',
                    ),
                  ),

                  Text(
                    '${_page + 1} / $totalPages',
                  ),

                  OutlinedButton(
                    onPressed:
                        _page >=
                                totalPages -
                                    1
                            ? null
                            : () {
                                setState(
                                  () {
                                    _page++;
                                  },
                                );
                              },
                    child: const Text(
                      'Вперёд',
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}