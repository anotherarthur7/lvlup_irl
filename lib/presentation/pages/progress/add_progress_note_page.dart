import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/progress_note.dart';

import '../../blocs/dashboard/dashboard_bloc.dart';

class AddProgressNotePage
    extends StatefulWidget {
  const AddProgressNotePage({
    super.key,
  });

  @override
  State<AddProgressNotePage>
      createState() =>
          _AddProgressNotePageState();
}

class _AddProgressNotePageState
    extends State<
        AddProgressNotePage> {
  final TextEditingController
      _controller =
      TextEditingController();

  String? _selectedActivityId;

  bool _isSaving = false;

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  Future<void> _save() async {
    final state =
        context
            .read<DashboardBloc>()
            .state;

    if (state
        is! DashboardLoaded) {
      return;
    }

    final text =
        _controller.text.trim();

    if (_selectedActivityId ==
        null) {
      ScaffoldMessenger.of(
              context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Выберите активность',
          ),
        ),
      );

      return;
    }

    if (text.isEmpty) {
      ScaffoldMessenger.of(
              context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Введите заметку',
          ),
        ),
      );

      return;
    }

    setState(() {
      _isSaving = true;
    });

    final note = ProgressNote(
      id: DateTime.now()
          .millisecondsSinceEpoch
          .toString(),
      activityId:
          _selectedActivityId!,
      text: text,
      createdAt: DateTime.now(),
    );

    context
        .read<DashboardBloc>()
        .add(
          AddProgressNoteEvent(
            note,
          ),
        );

    if (mounted) {
      Navigator.pop(context);
    }
  }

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

    return Scaffold(
      appBar: AppBar(
      actions: [
        
      ],
        
        title: const Text(
          'Новая заметка',
        ),
      ),
      body: ListView(
        padding:
            const EdgeInsets.all(
          20,
        ),
        children: [
          DropdownButtonFormField<
              String>(
            value:
                _selectedActivityId,
            decoration:
                const InputDecoration(
              labelText:
                  'Активность',
              border:
                  OutlineInputBorder(),
            ),
            items:
                activities.map(
              (
                activity,
              ) {
                return DropdownMenuItem(
                  value:
                      activity.id,
                  child: Text(
                    '${activity.icon} ${activity.name}',
                  ),
                );
              },
            ).toList(),
            onChanged: (value) {
              setState(() {
                _selectedActivityId =
                    value;
              });
            },
          ),

          const SizedBox(
            height: 20,
          ),

          TextField(
            controller:
                _controller,
            maxLines: 8,
            decoration:
                InputDecoration(
              hintText:
                  'Например:\nСегодня наконец понял как работает CI/CD',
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

          SizedBox(
            height: 58,
            child: FilledButton.icon(
              onPressed:
                  _isSaving
                      ? null
                      : _save,
              icon: const Icon(
                Icons.save,
              ),
              label: const Text(
                'Сохранить заметку',
              ),
            ),
          ),
        ],
      ),
    );
  }
}