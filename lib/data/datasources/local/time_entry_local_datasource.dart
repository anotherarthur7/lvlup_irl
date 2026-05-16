// lib/data/datasources/local/time_entry_local_datasource.dart

import 'package:hive_flutter/hive_flutter.dart';

import '../../models/time_entry_model.dart';

class TimeEntryLocalDataSource {
  static const String _boxName =
      'time_entries';

  Future<Box<TimeEntryModel>> _openBox() async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<TimeEntryModel>(_boxName);
    }

    return await Hive.openBox<TimeEntryModel>(
      _boxName,
    );
  }

  /// Получение всех записей
  Future<List<TimeEntryModel>> getAll() async {
    final box = await _openBox();

    final entries = box.values.toList();

    entries.sort(
      (a, b) => b.date.compareTo(a.date),
    );

    return entries;
  }

  /// Получение записей за сегодня
  Future<List<TimeEntryModel>>
      getTodayEntries() async {
    final box = await _openBox();

    final now = DateTime.now();

    final todayStart = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final tomorrowStart = todayStart.add(
      const Duration(days: 1),
    );

    final entries = box.values.where((entry) {
      return entry.date
              .isAfter(
                todayStart.subtract(
                  const Duration(
                    milliseconds: 1,
                  ),
                ),
              ) &&
          entry.date.isBefore(tomorrowStart);
    }).toList();

    entries.sort(
      (a, b) => b.createdAt.compareTo(
        a.createdAt,
      ),
    );

    return entries;
  }

  /// Получение записей за конкретную дату
  Future<List<TimeEntryModel>>
      getEntriesForDate(
    DateTime date,
  ) async {
    final box = await _openBox();

    final dayStart = DateTime(
      date.year,
      date.month,
      date.day,
    );

    final nextDay = dayStart.add(
      const Duration(days: 1),
    );

    final entries = box.values.where((entry) {
      return entry.date
              .isAfter(
                dayStart.subtract(
                  const Duration(
                    milliseconds: 1,
                  ),
                ),
              ) &&
          entry.date.isBefore(nextDay);
    }).toList();

    entries.sort(
      (a, b) => b.createdAt.compareTo(
        a.createdAt,
      ),
    );

    return entries;
  }

  /// Создание новой записи
  Future<void> create(
    TimeEntryModel entry,
  ) async {
    final box = await _openBox();

    await box.put(entry.id, entry);
  }

  /// Обновление записи
  Future<void> update(
    TimeEntryModel entry,
  ) async {
    final box = await _openBox();

      final updatedEntry = TimeEntryModel(
      id: entry.id,
      activityId: entry.activityId,
      duration: entry.duration,
      date: entry.date,
      note: entry.note,
      createdAt: entry.createdAt,
      updatedAt: DateTime.now(),
    );

    await box.put(
      updatedEntry.id,
      updatedEntry,
    );
  }

  /// Удаление всех записей активности
  Future<void> deleteByActivity(
    String activityId,
  ) async {
    final box = await _openBox();

    final keysToDelete = box.values
        .where(
          (entry) =>
              entry.activityId ==
              activityId,
        )
        .map(
          (entry) => entry.id,
        )
        .toList();

    await box.deleteAll(
      keysToDelete,
    );
  }

  /// Удаление записи
  Future<void> delete(
    String id,
  ) async {
    final box = await _openBox();

    await box.delete(id);
  }

  /// Очистка всех записей
  Future<void> clear() async {
    final box = await _openBox();

    await box.clear();
  }
}