// lib/presentation/pages/dashboard/widgets/edit_activity_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

import '../../../../domain/entities/activity.dart';
import '../../../../domain/entities/time_entry.dart';

import '../../../blocs/dashboard/dashboard_bloc.dart';

class EditActivitySheet
    extends StatefulWidget {
  final Activity activity;

  final Function(
    Activity updatedActivity,
  ) onSave;

  final VoidCallback onDelete;

  const EditActivitySheet({
    super.key,
    required this.activity,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<EditActivitySheet>
      createState() =>
          _EditActivitySheetState();
}

class _EditActivitySheetState
    extends State<EditActivitySheet> {
  late final TextEditingController
      _nameController;

  late final TextEditingController
      _emojiController;

  int _selectedColor = 0;

  @override
  void initState() {
    super.initState();

    _nameController =
        TextEditingController(
      text: widget.activity.name,
    );

    _emojiController =
        TextEditingController(
      text: widget.activity.icon,
    );

    _selectedColor =
        widget.activity.color;
  }

  Future<void>
      _pickColor() async {
    Color tempColor =
        Color(_selectedColor);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Выбери цвет',
          ),
          content:
              SingleChildScrollView(
            child: ColorPicker(
              pickerColor: tempColor,
              enableAlpha: false,
              hexInputBar: true,
              labelTypes: const [],
              pickerAreaHeightPercent:
                  0.8,
              onColorChanged: (
                color,
              ) {
                tempColor = color;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                );
              },
              child: const Text(
                'Отмена',
              ),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  _selectedColor =
                      tempColor.toARGB32();
                });

                Navigator.pop(
                  context,
                );
              },
              child: const Text(
                'Выбрать',
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void>
      _showAssignHoursDialog() async {
    final controller =
        TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Назначить часы',
          ),
          content: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              const Text(
                'Добавь любое количество часов к активности.',
              ),

              const SizedBox(
                height: 16,
              ),

              TextField(
                controller:
                    controller,
                keyboardType:
                    TextInputType
                        .number,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Количество часов',
                  border:
                      OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                );
              },
              child: const Text(
                'Отмена',
              ),
            ),
            FilledButton(
              onPressed: () {
                final text =
                    controller.text
                        .trim();

                final hours =
                    int.tryParse(
                  text,
                );

                if (hours ==
                    null) {
                  ScaffoldMessenger.of(
                          context)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Введите число',
                      ),
                    ),
                  );

                  return;
                }

                if (hours < 1 ||
                    hours >
                        600000) {
                  ScaffoldMessenger.of(
                          context)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Введите значение от 1 до 600000',
                      ),
                    ),
                  );

                  return;
                }

                final now =
                    DateTime.now();

                final entry =
                    TimeEntry(
                  id: now
                      .millisecondsSinceEpoch
                      .toString(),

                  activityId:
                      widget
                          .activity
                          .id,

                  duration:
                      hours * 60,

                  date: DateTime(
                    now.year,
                    now.month,
                    now.day,
                  ),

                  createdAt:
                      now,
                );

                context
                    .read<
                        DashboardBloc>()
                    .add(
                      AddTimeEntryEvent(
                        entry,
                      ),
                    );

                Navigator.pop(
                  context,
                );

                ScaffoldMessenger.of(
                        context)
                    .showSnackBar(
                  SnackBar(
                    content: Text(
                      '$hours ч. добавлено',
                    ),
                  ),
                );
              },
              child: const Text(
                'Добавить',
              ),
            ),
          ],
        );
      },
    );
  }

  void _saveActivity() {
    final name =
        _nameController.text
            .trim();

    final emoji =
        _emojiController.text
            .trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(
              context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Введите название активности',
          ),
        ),
      );

      return;
    }

    if (emoji.isEmpty) {
      ScaffoldMessenger.of(
              context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Введите emoji',
          ),
        ),
      );

      return;
    }

    final updatedActivity =
        Activity(
      id: widget.activity.id,
      name: name,
      icon: emoji,
      color: _selectedColor,
      createdAt:
          widget.activity.createdAt,
    );

    widget.onSave(
      updatedActivity,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    final emoji =
        _emojiController.text
            .trim();

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom:
            MediaQuery.of(context)
                    .viewInsets
                    .bottom +
                24,
      ),

      decoration: BoxDecoration(
        color:
            Theme.of(context)
                .cardColor,

        borderRadius:
            const BorderRadius.vertical(
          top: Radius.circular(
            28,
          ),
        ),
      ),

      child:
          SingleChildScrollView(
        child: Column(
          mainAxisSize:
              MainAxisSize.min,

          crossAxisAlignment:
              CrossAxisAlignment
                  .start,

          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,

                decoration:
                    BoxDecoration(
                  color: Colors.grey
                      .withValues(
                    alpha: 0.3,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                    999,
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            _PreviewCard(
              emoji: emoji,
              name: _nameController
                      .text
                      .trim()
                      .isEmpty
                  ? 'Активность'
                  : _nameController
                      .text
                      .trim(),
              color:
                  _selectedColor,
            ),

            const SizedBox(
              height: 28,
            ),

            Text(
              'Название',
              style: theme
                  .textTheme
                  .titleMedium
                  ?.copyWith(
                fontWeight:
                    FontWeight.w700,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            TextField(
              controller:
                  _nameController,

              maxLength: 24,

              onChanged: (_) {
                setState(() {});
              },

              decoration:
                  InputDecoration(
                hintText:
                    'Например: Гитара',

                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    18,
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            Text(
              'Emoji',
              style: theme
                  .textTheme
                  .titleMedium
                  ?.copyWith(
                fontWeight:
                    FontWeight.w700,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            TextField(
              controller:
                  _emojiController,

              onChanged: (_) {
                setState(() {});
              },

              decoration:
                  InputDecoration(
                hintText:
                    'Любой emoji',

                helperText:
                    'Можно вставить любой emoji. Несколько emoji могут выглядеть хуже.',

                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    18,
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 28,
            ),

            Text(
              'Цвет',
              style: theme
                  .textTheme
                  .titleMedium
                  ?.copyWith(
                fontWeight:
                    FontWeight.w700,
              ),
            ),

            const SizedBox(
              height: 14,
            ),

            SizedBox(
              width:
                  double.infinity,
              height: 56,
              child:
                  OutlinedButton.icon(
                onPressed:
                    _pickColor,

                style:
                    OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: Color(
                      _selectedColor,
                    ),
                    width: 2,
                  ),

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                      18,
                    ),
                  ),
                ),

                icon: Container(
                  width: 18,
                  height: 18,

                  decoration:
                      BoxDecoration(
                    color: Color(
                      _selectedColor,
                    ),

                    shape:
                        BoxShape.circle,
                  ),
                ),

                label: const Text(
                  'Выбрать цвет',
                ),
              ),
            ),

            const SizedBox(
              height: 18,
            ),

            SizedBox(
              width:
                  double.infinity,
              height: 56,

              child:
                  FilledButton.icon(
                onPressed:
                    _showAssignHoursDialog,

                icon: const Icon(
                  Icons.access_time,
                ),

                label: const Text(
                  'Назначить часы',
                ),
              ),
            ),

            const SizedBox(
              height: 18,
            ),

            SizedBox(
              width:
                  double.infinity,
              height: 64,

              child:
                  FilledButton.icon(
                onPressed:
                    _saveActivity,

                style:
                    FilledButton.styleFrom(
                  backgroundColor:
                      theme
                          .colorScheme
                          .primary,

                  textStyle:
                      const TextStyle(
                    fontSize: 16,
                    fontWeight:
                        FontWeight
                            .w700,
                  ),

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                      20,
                    ),
                  ),
                ),

                icon: const Icon(
                  Icons.save,
                ),

                label: const Text(
                  'Сохранить',
                ),
              ),
            ),

            const SizedBox(
              height: 14,
            ),

            SizedBox(
              width:
                  double.infinity,

              child:
                  OutlinedButton.icon(
                onPressed:
                    () async {
                  final navigator =
                      Navigator.of(
                    context,
                  );

                  final shouldDelete =
                      await showDialog<
                          bool>(
                    context:
                        context,
                    builder:
                        (
                      context,
                    ) {
                      return AlertDialog(
                        title:
                            const Text(
                          'Удалить активность?',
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

                            style:
                                FilledButton.styleFrom(
                              backgroundColor:
                                  Colors.red,
                            ),

                            child:
                                const Text(
                              'Удалить',
                            ),
                          ),
                        ],
                      );
                    },
                  );

                  if (shouldDelete ==
                      true) {
                    widget.onDelete();

                    navigator.pop();
                  }
                },

                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),

                label: const Text(
                  'Удалить активность',
                  style: TextStyle(
                    color: Colors.red,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emojiController.dispose();

    super.dispose();
  }
}

class _PreviewCard
    extends StatelessWidget {
  final String emoji;

  final String name;

  final int color;

  const _PreviewCard({
    required this.emoji,
    required this.name,
    required this.color,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final parsedColor =
        Color(color);

    final hasEmoji =
        emoji.trim().isNotEmpty;

    return Container(
      padding:
          const EdgeInsets.all(
        22,
      ),

      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(
          28,
        ),

        color: parsedColor
            .withValues(
          alpha: 0.12,
        ),
      ),

      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,

            decoration:
                BoxDecoration(
              shape:
                  BoxShape.circle,

              color: parsedColor
                  .withValues(
                alpha: 0.18,
              ),
            ),

            child: Center(
              child: hasEmoji
                  ? Text(
                      emoji,
                      style:
                          const TextStyle(
                        fontSize: 34,
                      ),
                    )
                  : Icon(
                      Icons
                          .emoji_emotions_outlined,
                      size: 32,
                      color: parsedColor,
                    ),
            ),
          ),

          const SizedBox(
            width: 18,
          ),

          Expanded(
            child: Text(
              name,
              style:
                  const TextStyle(
                fontSize: 24,
                fontWeight:
                    FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}