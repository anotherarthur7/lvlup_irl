// lib/presentation/pages/stats/stats_page.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/time_entry.dart';

import '../../blocs/dashboard/dashboard_bloc.dart';

enum StatsPeriod {
  day,
  week,
  month,
  year,
  all,
}

enum StatsView {
  pie,
  bars,
}

class StatsPage extends StatefulWidget {
  const StatsPage({
    super.key,
  });

  @override
  State<StatsPage> createState() =>
      _StatsPageState();
}

class _StatsPageState
    extends State<StatsPage> {
  StatsPeriod _selectedPeriod =
      StatsPeriod.week;

  StatsView _selectedView =
      StatsView.pie;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Статистика',
        ),
      ),

      body: BlocBuilder<
          DashboardBloc,
          DashboardState>(
        builder: (
          context,
          state,
        ) {
          if (state
              is! DashboardLoaded) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final filteredEntries =
              _filterEntries(
            state.todayEntries,
          );

          final totals =
              _calculateTotals(
            filteredEntries,
          );

          final activitiesMap = {
            for (final activity
                in state.activities)
              activity.id: activity,
          };

          final chartItems =
              totals.entries
                  .where(
                    (entry) =>
                        activitiesMap[
                            entry.key] !=
                        null,
                  )
                  .toList()
                ..sort(
                  (a, b) =>
                      b.value.compareTo(
                    a.value,
                  ),
                );

          final totalMinutes =
              totals.values.fold(
            0,
            (a, b) => a + b,
          );

          if (chartItems.isEmpty) {
            return const Center(
              child: Text(
                'Нет данных за выбранный период',
              ),
            );
          }

          final maxMinutes =
              chartItems
                  .map(
                    (e) => e.value,
                  )
                  .reduce(
                    (a, b) =>
                        a > b
                            ? a
                            : b,
                  );

          final roundedMaxY =
              _roundedChartMax(
            maxMinutes,
          );

          final middleY =
              roundedMaxY / 2;

          return SingleChildScrollView(
            padding:
                const EdgeInsets.all(
              20,
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [
                Row(
                  children: [
                    Expanded(
                      child:
                          DropdownButtonFormField<
                              StatsPeriod>(
                        initialValue:
                            _selectedPeriod,

                        decoration:
                            const InputDecoration(
                          labelText:
                              'Период',
                          border:
                              OutlineInputBorder(),
                        ),

                        items:
                            StatsPeriod
                                .values
                                .map(
                          (period) {
                            return DropdownMenuItem(
                              value:
                                  period,
                              child: Text(
                                _periodLabel(
                                  period,
                                ),
                              ),
                            );
                          },
                        ).toList(),

                        onChanged:
                            (value) {
                          if (value ==
                              null) {
                            return;
                          }

                          setState(() {
                            _selectedPeriod =
                                value;
                          });
                        },
                      ),
                    ),

                    const SizedBox(
                      width: 16,
                    ),

                    Expanded(
                      child:
                          DropdownButtonFormField<
                              StatsView>(
                        initialValue:
                            _selectedView,

                        decoration:
                            const InputDecoration(
                          labelText:
                              'Вид',
                          border:
                              OutlineInputBorder(),
                        ),

                        items:
                            const [
                          DropdownMenuItem(
                            value:
                                StatsView
                                    .pie,
                            child: Text(
                              'Круговая',
                            ),
                          ),

                          DropdownMenuItem(
                            value:
                                StatsView
                                    .bars,
                            child: Text(
                              'Столбцы',
                            ),
                          ),
                        ],

                        onChanged:
                            (value) {
                          if (value ==
                              null) {
                            return;
                          }

                          setState(() {
                            _selectedView =
                                value;
                          });
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 28,
                ),

                Text(
                  'Всего времени: ${(totalMinutes / 60).toStringAsFixed(1)} ч',
                  style:
                      const TextStyle(
                    fontSize: 24,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 28,
                ),

                SizedBox(
                  height: 320,

                  child:
                      _selectedView ==
                              StatsView
                                  .pie
                          ? PieChart(
                              PieChartData(
                                sectionsSpace:
                                    4,

                                centerSpaceRadius:
                                    70,

                                sections:
                                    chartItems
                                        .map(
                                  (
                                    entry,
                                  ) {
                                    final activity =
                                        activitiesMap[
                                            entry.key]!;

                                    return PieChartSectionData(
                                      value: entry
                                          .value
                                          .toDouble(),

                                      color:
                                          Color(
                                        activity
                                            .color,
                                      ),

                                      radius:
                                          90,

                                      title:
                                          '',
                                    );
                                  },
                                ).toList(),
                              ),
                            )
                          : Padding(
                              padding:
                                  const EdgeInsets.only(
                                right:
                                    20,
                                top:
                                    12,
                                bottom:
                                    42,
                              ),

                              child:
                                  BarChart(
                                BarChartData(
                                  alignment:
                                      BarChartAlignment
                                          .spaceAround,

                                  maxY:
                                      roundedMaxY,

                                  minY:
                                      0,

                                  gridData:
                                      FlGridData(
                                    show:
                                        true,

                                    horizontalInterval:
                                        middleY,

                                    drawVerticalLine:
                                        false,
                                  ),

                                  borderData:
                                      FlBorderData(
                                    show:
                                        false,
                                  ),

                                  titlesData:
                                      FlTitlesData(
                                    topTitles:
                                        const AxisTitles(
                                      sideTitles:
                                          SideTitles(
                                        showTitles:
                                            false,
                                      ),
                                    ),

                                    rightTitles:
                                        const AxisTitles(
                                      sideTitles:
                                          SideTitles(
                                        showTitles:
                                            false,
                                      ),
                                    ),

                                    leftTitles:
                                        AxisTitles(
                                      sideTitles:
                                          SideTitles(
                                        showTitles:
                                            true,

                                        reservedSize:
                                            44,

                                        interval:
                                            middleY,

                                        getTitlesWidget:
                                            (
                                          value,
                                          meta,
                                        ) {
                                          return Padding(
                                            padding:
                                                const EdgeInsets.only(
                                              right:
                                                  6,
                                            ),
                                            child:
                                                Text(
                                              '${(value / 60).toStringAsFixed(0)}ч',
                                              style:
                                                  const TextStyle(
                                                fontSize:
                                                    11,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),

                                    bottomTitles:
                                        AxisTitles(
                                      sideTitles:
                                          SideTitles(
                                        reservedSize:
                                            50,

                                        showTitles:
                                            true,

                                        getTitlesWidget:
                                            (
                                          value,
                                          meta,
                                        ) {
                                          final index =
                                              value
                                                  .toInt();

                                          if (index <
                                                  0 ||
                                              index >=
                                                  chartItems.length) {
                                            return const SizedBox
                                                .shrink();
                                          }

                                          final activity =
                                              activitiesMap[
                                                  chartItems[index]
                                                      .key]!;

                                          return Padding(
                                            padding:
                                                const EdgeInsets.only(
                                              top:
                                                  10,
                                            ),

                                            child:
                                                Text(
                                              activity
                                                  .icon,

                                              style:
                                                  const TextStyle(
                                                fontSize:
                                                    22,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),

                                  barGroups:
                                      chartItems
                                          .asMap()
                                          .entries
                                          .map(
                                    (
                                      entry,
                                    ) {
                                      final index =
                                          entry.key;

                                      final value =
                                          entry
                                              .value
                                              .value;

                                      final activity =
                                          activitiesMap[
                                              entry
                                                  .value
                                                  .key]!;

                                      return BarChartGroupData(
                                        x:
                                            index,

                                        barRods: [
                                          BarChartRodData(
                                            toY:
                                                value.toDouble(),

                                            width:
                                                24,

                                            color:
                                                Color(
                                              activity
                                                  .color,
                                            ),

                                            borderRadius:
                                                BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ).toList(),
                                ),
                              ),
                            ),
                ),

                const SizedBox(
                  height: 32,
                ),

                const Text(
                  'Распределение времени',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 18,
                ),

                Column(
                  children:
                      chartItems.map(
                    (entry) {
                      final activity =
                          activitiesMap[
                              entry.key]!;

                      final percent =
                          (entry.value /
                                  totalMinutes) *
                              100;

                      final hours =
                          entry.value /
                              60;

                      return Container(
                        margin:
                            const EdgeInsets.only(
                          bottom: 14,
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
                            18,
                          ),
                        ),

                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width:
                                      14,

                                  height:
                                      14,

                                  decoration:
                                      BoxDecoration(
                                    color:
                                        Color(
                                      activity
                                          .color,
                                    ),

                                    shape:
                                        BoxShape.circle,
                                  ),
                                ),

                                const SizedBox(
                                  width:
                                      12,
                                ),

                                Text(
                                  activity
                                      .icon,

                                  style:
                                      const TextStyle(
                                    fontSize:
                                        24,
                                  ),
                                ),

                                const SizedBox(
                                  width:
                                      12,
                                ),

                                Expanded(
                                  child:
                                      Text(
                                    activity
                                        .name,

                                    style:
                                        const TextStyle(
                                      fontWeight:
                                          FontWeight.bold,

                                      fontSize:
                                          16,
                                    ),
                                  ),
                                ),

                                Text(
                                  '${percent.toStringAsFixed(1)}%',

                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight.bold,

                                    fontSize:
                                        16,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                              height:
                                  12,
                            ),

                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(
                                999,
                              ),

                              child:
                                  LinearProgressIndicator(
                                value:
                                    percent /
                                        100,

                                minHeight:
                                    10,

                                backgroundColor:
                                    Colors.grey.withValues(
                                  alpha:
                                      0.15,
                                ),

                                valueColor:
                                    AlwaysStoppedAnimation(
                                  Color(
                                    activity
                                        .color,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                              height:
                                  10,
                            ),

                            Align(
                              alignment:
                                  Alignment
                                      .centerLeft,

                              child: Text(
                                '${hours.toStringAsFixed(1)} ч',

                                style:
                                    TextStyle(
                                  color: Colors
                                      .grey[600],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ).toList(),
                ),

                const SizedBox(
                  height: 40,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  double _roundedChartMax(
    int maxMinutes,
  ) {
    if (maxMinutes <= 60) {
      return 60;
    }

    final hours =
        maxMinutes / 60;

    final roundedHours =
        (hours / 5).ceil() * 5;

    return (roundedHours * 60)
        .toDouble();
  }

  List<TimeEntry> _filterEntries(
    List<TimeEntry> entries,
  ) {
    final now = DateTime.now();

    switch (_selectedPeriod) {
      case StatsPeriod.day:
        return entries.where(
          (entry) {
            return entry.date.year ==
                    now.year &&
                entry.date.month ==
                    now.month &&
                entry.date.day ==
                    now.day;
          },
        ).toList();

      case StatsPeriod.week:
        final start =
            now.subtract(
          Duration(
            days:
                now.weekday - 1,
          ),
        );

        return entries.where(
          (entry) {
            return entry.date.isAfter(
                  start.subtract(
                    const Duration(
                      days: 1,
                    ),
                  ),
                ) &&
                entry.date.isBefore(
                  now.add(
                    const Duration(
                      days: 1,
                    ),
                  ),
                );
          },
        ).toList();

      case StatsPeriod.month:
        return entries.where(
          (entry) {
            return entry.date.year ==
                    now.year &&
                entry.date.month ==
                    now.month;
          },
        ).toList();

      case StatsPeriod.year:
        return entries.where(
          (entry) {
            return entry.date.year ==
                now.year;
          },
        ).toList();

      case StatsPeriod.all:
        return entries;
    }
  }

  Map<String, int>
      _calculateTotals(
    List<TimeEntry> entries,
  ) {
    final Map<String, int>
        totals = {};

    for (final entry
        in entries) {
      totals.update(
        entry.activityId,
        (value) =>
            value +
            entry.duration,

        ifAbsent: () =>
            entry.duration,
      );
    }

    return totals;
  }

  String _periodLabel(
    StatsPeriod period,
  ) {
    switch (period) {
      case StatsPeriod.day:
        return 'День';

      case StatsPeriod.week:
        return 'Неделя';

      case StatsPeriod.month:
        return 'Месяц';

      case StatsPeriod.year:
        return 'Год';

      case StatsPeriod.all:
        return 'Всё время';
    }
  }
}