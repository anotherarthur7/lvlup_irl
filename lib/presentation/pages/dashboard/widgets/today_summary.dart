// lib/presentation/pages/dashboard/widgets/today_summary.dart

import 'package:flutter/material.dart';

import '../../../../domain/entities/activity.dart';
import '../../../../domain/entities/time_entry.dart';

class TodaySummary
    extends StatelessWidget {
  final List<TimeEntry> entries;

  final int totalMinutes;

  final Map<String, Activity>
      activitiesMap;

  const TodaySummary({
    super.key,
    required this.entries,
    required this.totalMinutes,
    required this.activitiesMap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final hours =
        totalMinutes ~/ 60;

    final minutes =
        totalMinutes % 60;

    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.all(
              20,
            ),
            decoration:
                BoxDecoration(
              borderRadius:
                  BorderRadius.circular(
                24,
              ),
              gradient:
                  LinearGradient(
                colors: [
                  Theme.of(context)
                      .colorScheme
                      .primary,
                  Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(
                        alpha: 0.7,
                      ),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                const Text(
                  'Сегодня',
                  style: TextStyle(
                    color:
                        Colors.white70,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                Text(
                  hours > 0
                      ? '$hours ч $minutes мин'
                      : '$minutes мин',
                  style:
                      const TextStyle(
                    color:
                        Colors.white,
                    fontSize: 34,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 8,
                ),

                Text(
                  '${entries.length} записей',
                  style:
                      const TextStyle(
                    color:
                        Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(
            height: 28,
          ),

          const Text(
            'История',
            style: TextStyle(
              fontSize: 22,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 16,
          ),

          if (entries.isEmpty)
            Container(
              width:
                  double.infinity,
              padding:
                  const EdgeInsets.all(
                24,
              ),
              decoration:
                  BoxDecoration(
                color: Theme.of(
                        context)
                    .cardColor,
                borderRadius:
                    BorderRadius.circular(
                  20,
                ),
              ),
              child: const Text(
                'Сегодня пока нет записей',
                textAlign:
                    TextAlign.center,
              ),
            )
          else
            Column(
              children: entries.reversed
                  .map(
                (entry) {
                  final activity =
                      activitiesMap[
                          entry
                              .activityId];

                  if (activity ==
                      null) {
                    return const SizedBox
                        .shrink();
                  }

                  final entryHours =
                      entry.duration ~/
                          60;

                  final entryMinutes =
                      entry.duration %
                          60;

                  return Container(
                    margin:
                        const EdgeInsets.only(
                      bottom: 12,
                    ),
                    padding:
                        const EdgeInsets.all(
                      16,
                    ),
                    decoration:
                        BoxDecoration(
                      color: Theme.of(
                              context)
                          .cardColor,
                      borderRadius:
                          BorderRadius.circular(
                        20,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration:
                              BoxDecoration(
                            color: Color(
                              activity
                                  .color,
                            ).withValues(
                              alpha: 0.16,
                            ),
                            borderRadius:
                                BorderRadius.circular(
                              16,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              activity.icon,
                              style:
                                  const TextStyle(
                                fontSize:
                                    26,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                          width: 16,
                        ),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              Text(
                                activity
                                    .name,
                                style:
                                    const TextStyle(
                                  fontSize:
                                      16,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                ),
                              ),

                              const SizedBox(
                                height:
                                    4,
                              ),

                              Text(
                                '${entry.createdAt.hour.toString().padLeft(2, '0')}:${entry.createdAt.minute.toString().padLeft(2, '0')}',
                                style:
                                    TextStyle(
                                  color: Colors
                                      .grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),

                        Text(
                          entryHours > 0
                              ? '+$entryHours ч $entryMinutes мин'
                              : '+$entryMinutes мин',
                          style:
                              TextStyle(
                            color: Color(
                              activity
                                  .color,
                            ),
                            fontWeight:
                                FontWeight
                                    .bold,
                            fontSize:
                                15,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ).toList(),
            ),
        ],
      ),
    );
  }
}