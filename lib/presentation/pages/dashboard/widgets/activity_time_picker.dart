// lib/presentation/pages/dashboard/widgets/activity_time_picker.dart

import 'package:flutter/material.dart';

class ActivityTimePickerDialog extends StatefulWidget {
  final String activityId;
  final String activityName;
  final String activityIcon;

  final Function(
    String activityId,
    int minutes,
  ) onTimeSelected;

  const ActivityTimePickerDialog({
    super.key,
    required this.activityId,
    required this.activityName,
    required this.activityIcon,
    required this.onTimeSelected,
  });

  @override
  State<ActivityTimePickerDialog> createState() =>
      _ActivityTimePickerDialogState();
}

class _ActivityTimePickerDialogState
    extends State<ActivityTimePickerDialog> {
  int _selectedMinutes = 30;

  final List<int> _presets = [
    5,
    10,
    15,
    20,
    25,
    30,
    45,
    60,
    90,
    120,
  ];

@override
Widget build(BuildContext context) {
  final theme = Theme.of(context);

  return Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 24,
    ),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        color: theme.scaffoldBackgroundColor,
      ),

      // FIX: prevents RenderFlex overflow in tests/small screens
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Header(
              icon: widget.activityIcon,
              title: widget.activityName,
            ),

            const SizedBox(height: 28),

            _SelectedTimeDisplay(
              minutes: _selectedMinutes,
            ),

            const SizedBox(height: 28),

            _PresetGrid(
              presets: _presets,
              selectedMinutes: _selectedMinutes,
              onSelected: (minutes) {
                setState(() {
                  _selectedMinutes = minutes;
                });
              },
            ),

            const SizedBox(height: 28),

            _SliderSection(
              value: _selectedMinutes.toDouble(),
              onChanged: (value) {
                setState(() {
                  _selectedMinutes = value.round();
                });
              },
            ),

            const SizedBox(height: 30),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize:
                          const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      'Отмена',
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onTimeSelected(
                        widget.activityId,
                        _selectedMinutes,
                      );

                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      minimumSize:
                          const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      'Добавить',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
}

class _Header extends StatelessWidget {
  final String icon;
  final String title;

  const _Header({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colorScheme.primary
                .withValues(alpha: 0.10),
          ),
          child: Center(
            child: Text(
              icon,
              style: const TextStyle(
                fontSize: 42,
              ),
            ),
          ),
        ),

        const SizedBox(height: 18),

        Text(
          title,
          textAlign: TextAlign.center,
          style:
              theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Сколько времени вы потратили?',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.hintColor,
          ),
        ),
      ],
    );
  }
}

class _SelectedTimeDisplay extends StatelessWidget {
  final int minutes;

  const _SelectedTimeDisplay({
    required this.minutes,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final hours = minutes ~/ 60;
    final mins = minutes % 60;

    final formatted =
        hours > 0
            ? '$hours ч $mins мин'
            : '$mins мин';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 22,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.primary
            .withValues(alpha: 0.08),
      ),
      child: Column(
        children: [
          Text(
            'Выбрано времени',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.hintColor,
            ),
          ),

          const SizedBox(height: 10),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Text(
              formatted,
              key: ValueKey(formatted),
              style:
                  theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetGrid extends StatelessWidget {
  final List<int> presets;
  final int selectedMinutes;

  final ValueChanged<int> onSelected;

  const _PresetGrid({
    required this.presets,
    required this.selectedMinutes,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: presets.map((minutes) {
        final selected =
            selectedMinutes == minutes;

        return _PresetChip(
          minutes: minutes,
          selected: selected,
          onTap: () => onSelected(minutes),
        );
      }).toList(),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final int minutes;
  final bool selected;
  final VoidCallback onTap;

  const _PresetChip({
    required this.minutes,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      child: Material(
        color: selected
            ? theme.colorScheme.primary
            : theme.colorScheme.primary
                .withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 12,
            ),
            child: Text(
              '$minutes мин',
              style:
                  theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: selected
                    ? Colors.white
                    : theme.colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SliderSection extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _SliderSection({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Slider(
          value: value,
          min: 5,
          max: 180,
          divisions: 35,
          label: '${value.round()} мин',
          onChanged: onChanged,
        ),

        const Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
          children: [
            Text('5 мин'),
            Text('3 часа'),
          ],
        ),
      ],
    );
  }
}