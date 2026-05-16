// lib/presentation/pages/dashboard/widgets/quick_add_grid.dart

import 'package:flutter/material.dart';

import '../../../../domain/entities/activity.dart';

class QuickAddGrid extends StatelessWidget {
  final List<Activity> activities;

  final Function(
    Activity activity,
    int duration,
  ) onQuickAdd;

  const QuickAddGrid({
    super.key,
    required this.activities,
    required this.onQuickAdd,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    if (activities.isEmpty) {
      return const _EmptyState();
    }

    return LayoutBuilder(
      builder: (
        context,
        constraints,
      ) {
        final screenWidth =
            constraints.maxWidth;

        final isCompact =
            screenWidth < 380;

        return GridView.builder(
          shrinkWrap: true,
          physics:
              const NeverScrollableScrollPhysics(),
          itemCount:
              activities.length,
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 12 : 16,
          ),
          gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing:
                isCompact ? 10 : 12,
            crossAxisSpacing:
                isCompact ? 10 : 12,
            childAspectRatio:
                isCompact
                    ? 0.92
                    : 1.08,
          ),
          itemBuilder: (
            context,
            index,
          ) {
            final activity =
                activities[index];

            return _QuickAddCard(
              activity: activity,
              compact: isCompact,
              onTap: () async {
                final duration =
                    await _showDurationPicker(
                  context,
                  activity,
                );

                if (duration != null &&
                    context.mounted) {
                  onQuickAdd(
                    activity,
                    duration,
                  );
                }
              },
            );
          },
        );
      },
    );
  }

  Future<int?> _showDurationPicker(
    BuildContext context,
    Activity activity,
  ) {
    double sliderValue = 30;

    return showModalBottomSheet<int>(
      context: context,
      backgroundColor:
          Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (
            context,
            setModalState,
          ) {
            return Container(
              padding:
                  const EdgeInsets.all(
                24,
              ),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(
                  top: Radius.circular(
                    28,
                  ),
                ),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Row(
                      children: [
                        Text(
                          activity.icon,
                          style:
                              const TextStyle(
                            fontSize: 32,
                          ),
                        ),

                        const SizedBox(
                          width: 12,
                        ),

                        Expanded(
                          child: Text(
                            activity.name,
                            style:
                                Theme.of(
                                      context,
                                    )
                                    .textTheme
                                    .titleLarge,
                            maxLines: 1,
                            overflow:
                                TextOverflow
                                    .ellipsis,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 28,
                    ),

                    Center(
                      child: Text(
                        '${sliderValue.round()} мин',
                        style:
                            Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                ),
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    Slider(
                      value: sliderValue,
                      min: 5,
                      max: 180,
                      divisions: 35,
                      label:
                          '${sliderValue.round()} мин',
                      onChanged: (
                        value,
                      ) {
                        setModalState(() {
                          sliderValue =
                              value;
                        });
                      },
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    const Row(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,
                      children: [
                        Text('5 мин'),
                        Text('3 часа'),
                      ],
                    ),

                    const SizedBox(
                      height: 28,
                    ),

                    SizedBox(
                      width:
                          double.infinity,
                      child:
                          FilledButton(
                        onPressed: () {
                          Navigator.pop(
                            context,
                            sliderValue
                                .round(),
                          );
                        },
                        child:
                            const Text(
                          'Добавить',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _QuickAddCard
    extends StatefulWidget {
  final Activity activity;

  final VoidCallback onTap;

  final bool compact;

  const _QuickAddCard({
    required this.activity,
    required this.onTap,
    required this.compact,
  });

  @override
  State<_QuickAddCard>
      createState() =>
          _QuickAddCardState();
}

class _QuickAddCardState
    extends State<_QuickAddCard> {
  bool _pressed = false;

  @override
  Widget build(
    BuildContext context,
  ) {
    final color = Color(
      widget.activity.color,
    );

    final compact =
        widget.compact;

    return AnimatedScale(
      duration: const Duration(
        milliseconds: 120,
      ),
      scale: _pressed ? 0.97 : 1,
      child: GestureDetector(
        onTapDown: (_) {
          setState(() {
            _pressed = true;
          });
        },
        onTapUp: (_) {
          setState(() {
            _pressed = false;
          });

          widget.onTap();
        },
        onTapCancel: () {
          setState(() {
            _pressed = false;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(
            milliseconds: 180,
          ),
          padding: EdgeInsets.all(
            compact ? 10 : 14,
          ),
          decoration: BoxDecoration(
            color: color.withValues(
              alpha: 0.12,
            ),
            borderRadius:
                BorderRadius.circular(
              22,
            ),
            border: Border.all(
              color:
                  color.withValues(
                alpha: 0.22,
              ),
            ),
          ),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment
                    .center,
            children: [
              AnimatedContainer(
                duration:
                    const Duration(
                  milliseconds:
                      180,
                ),
                height:
                    compact ? 44 : 52,
                width:
                    compact ? 44 : 52,
                decoration:
                    BoxDecoration(
                  color:
                      color.withValues(
                    alpha: 0.16,
                  ),
                  shape:
                      BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    widget.activity.icon,
                    style:
                        TextStyle(
                      fontSize:
                          compact
                              ? 22
                              : 26,
                    ),
                  ),
                ),
              ),

              SizedBox(
                height:
                    compact ? 8 : 10,
              ),

              Text(
                widget.activity.name,
                maxLines: 2,
                overflow:
                    TextOverflow
                        .ellipsis,
                textAlign:
                    TextAlign.center,
                style: Theme.of(
                      context,
                    )
                    .textTheme
                    .titleSmall
                    ?.copyWith(
                      fontSize:
                          compact
                              ? 13
                              : 15,
                      fontWeight:
                          FontWeight
                              .w600,
                    ),
              ),

              SizedBox(
                height:
                    compact ? 4 : 6,
              ),

              Text(
                'Быстро добавить',
                maxLines: 1,
                overflow:
                    TextOverflow
                        .ellipsis,
                textAlign:
                    TextAlign.center,
                style: Theme.of(
                      context,
                    )
                    .textTheme
                    .bodySmall
                    ?.copyWith(
                      fontSize:
                          compact
                              ? 11
                              : 12,
                      color: Theme.of(
                            context,
                          )
                          .colorScheme
                          .onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState
    extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(
        vertical: 32,
        horizontal: 24,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(
              alpha: 0.3,
            ),
        borderRadius:
            BorderRadius.circular(
          24,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons
                .auto_awesome_outlined,
            size: 48,
            color: Theme.of(
              context,
            ).colorScheme.primary,
          ),

          const SizedBox(
            height: 16,
          ),

          Text(
            'Нет активностей',
            style: Theme.of(
                  context,
                )
                .textTheme
                .titleMedium
                ?.copyWith(
                  fontWeight:
                      FontWeight.w700,
                ),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(
            'Добавьте первую активность\nчтобы начать отслеживание',
            textAlign:
                TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}