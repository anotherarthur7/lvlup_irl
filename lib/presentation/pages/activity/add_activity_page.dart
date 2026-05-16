// lib/presentation/pages/activity/add_activity_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

import '../../blocs/dashboard/dashboard_bloc.dart';

import '../../../domain/entities/activity.dart';

class AddActivityPage
    extends StatefulWidget {
  const AddActivityPage({
    super.key,
  });

  @override
  State<AddActivityPage>
      createState() =>
          _AddActivityPageState();
}

class _AddActivityPageState
    extends State<AddActivityPage> {
  final _formKey =
      GlobalKey<FormState>();

  final TextEditingController
      _nameController =
      TextEditingController();

  final TextEditingController
      _emojiController =
      TextEditingController();

  int _selectedColor =
      0xFF9B7BFF;

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();

    _emojiController.dispose();

    super.dispose();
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
              pickerColor:
                  tempColor,

              enableAlpha:
                  false,

              hexInputBar:
                  true,

              labelTypes:
                  const [],

              pickerAreaHeightPercent:
                  0.8,

              onColorChanged:
                  (
                color,
              ) {
                tempColor =
                    color;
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
                      tempColor
                          .toARGB32();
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
      _createActivity() async {
    if (!_formKey.currentState!
        .validate()) {
      return;
    }

    final emoji =
        _emojiController.text
            .trim();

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

    FocusScope.of(context)
        .unfocus();

    setState(() {
      _isSaving = true;
    });

    try {
      final activity =
          Activity(
        id: DateTime.now()
            .millisecondsSinceEpoch
            .toString(),

        name:
            _nameController.text
                .trim(),

        icon: emoji,

        color:
            _selectedColor,

        createdAt:
            DateTime.now(),
      );

      context
          .read<DashboardBloc>()
          .add(
            CreateActivityEvent(
              activity,
            ),
          );

      if (mounted) {
        Navigator.pop(
          context,
          true,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
                context)
            .showSnackBar(
          SnackBar(
            content: Text(
              'Ошибка: $e',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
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

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Новая активность',
        ),

        centerTitle: true,
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,

          child: ListView(
            padding:
                const EdgeInsets.all(
              20,
            ),

            children: [
              _PreviewCard(
                emoji: emoji,

                name: _nameController
                        .text
                        .trim()
                        .isEmpty
                    ? 'Название активности'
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

              TextFormField(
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

                validator: (
                  value,
                ) {
                  final text =
                      value?.trim() ??
                          '';

                  if (text
                      .isEmpty) {
                    return 'Введите название';
                  }

                  return null;
                },
              ),

              const SizedBox(
                height: 28,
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
                height: 24,
              ),

              SizedBox(
                height: 64,

                child:
                    FilledButton.icon(
                  onPressed:
                      _isSaving
                          ? null
                          : _createActivity,

                  style:
                      FilledButton.styleFrom(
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

                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                              CircularProgressIndicator(
                            strokeWidth:
                                2,
                          ),
                        )
                      : const Icon(
                          Icons.add,
                        ),

                  label: Text(
                    _isSaving
                        ? 'Создание...'
                        : 'Создать активность',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
          30,
        ),

        color: parsedColor
            .withValues(
          alpha: 0.12,
        ),
      ),

      child: Row(
        children: [
          Container(
            width: 74,
            height: 74,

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
                        fontSize: 36,
                      ),
                    )
                  : Icon(
                      Icons
                          .emoji_emotions_outlined,
                      size: 34,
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