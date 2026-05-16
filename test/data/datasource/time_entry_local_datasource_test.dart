// test/data/datasources/time_entry_local_datasource_test.dart

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:hive/hive.dart';

import 'package:lvlup_irl/data/datasources/local/time_entry_local_datasource.dart';
import 'package:lvlup_irl/data/models/time_entry_model.dart';

void main() {
  late TimeEntryLocalDataSource
      datasource;

  late Directory testDirectory;

  setUp(() async {
    testDirectory =
        await Directory.systemTemp.createTemp();

    Hive.init(testDirectory.path);

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(
        TimeEntryModelAdapter(),
      );
    }

    datasource =
        TimeEntryLocalDataSource();
  });

  tearDown(() async {
    await Hive.deleteFromDisk();

    await testDirectory.delete(
      recursive: true,
    );
  });

  group(
    'TimeEntryLocalDataSource tests',
    () {
      test(
        'should create and retrieve entries',
        () async {
          final entry = TimeEntryModel(
            id: '1',
            activityId: 'activity_1',
            duration: 45,
            date: DateTime.now(),
            note: 'Тест',
            createdAt: DateTime.now(),
            updatedAt: null,
          );

          await datasource.create(entry);

          final entries =
              await datasource.getAll();

          expect(
            entries.length,
            1,
          );

          expect(
            entries.first.id,
            '1',
          );

          expect(
            entries.first.duration,
            45,
          );
        },
      );

      test(
        'should return today entries only',
        () async {
          final todayEntry =
              TimeEntryModel(
            id: 'today',
            activityId: 'activity_1',
            duration: 30,
            date: DateTime.now(),
            note: null,
            createdAt: DateTime.now(),
            updatedAt: null,
          );

          final oldEntry =
              TimeEntryModel(
            id: 'old',
            activityId: 'activity_2',
            duration: 60,
            date: DateTime.now().subtract(
              const Duration(days: 3),
            ),
            note: null,
            createdAt: DateTime.now(),
            updatedAt: null,
          );

          await datasource.create(
            todayEntry,
          );

          await datasource.create(
            oldEntry,
          );

          final todayEntries =
              await datasource
                  .getTodayEntries();

          expect(
            todayEntries.length,
            1,
          );

          expect(
            todayEntries.first.id,
            'today',
          );
        },
      );

      test(
        'should delete entries correctly',
        () async {
          final entry = TimeEntryModel(
            id: 'delete_test',
            activityId: 'activity_1',
            duration: 20,
            date: DateTime.now(),
            note: null,
            createdAt: DateTime.now(),
            updatedAt: null,
          );

          await datasource.create(entry);

          await datasource.delete(
            'delete_test',
          );

          final entries =
              await datasource.getAll();

          expect(
            entries.isEmpty,
            true,
          );
        },
      );

      test(
        'should update entries correctly',
        () async {
          final entry = TimeEntryModel(
            id: 'update_test',
            activityId: 'activity_1',
            duration: 15,
            date: DateTime.now(),
            note: 'Старое',
            createdAt: DateTime.now(),
            updatedAt: null,
          );

          await datasource.create(entry);

          final updated =
              TimeEntryModel(
            id: 'update_test',
            activityId: 'activity_1',
            duration: 90,
            date: entry.date,
            note: 'Новое',
            createdAt: entry.createdAt,
            updatedAt: DateTime.now(),
          );

          await datasource.update(
            updated,
          );

          final entries =
              await datasource.getAll();

          expect(
            entries.first.duration,
            90,
          );

          expect(
            entries.first.note,
            'Новое',
          );
        },
      );

      test(
        'should clear all entries',
        () async {
          final entry1 = TimeEntryModel(
            id: '1',
            activityId: 'a1',
            duration: 10,
            date: DateTime.now(),
            note: null,
            createdAt: DateTime.now(),
            updatedAt: null,
          );

          final entry2 = TimeEntryModel(
            id: '2',
            activityId: 'a2',
            duration: 20,
            date: DateTime.now(),
            note: null,
            createdAt: DateTime.now(),
            updatedAt: null,
          );

          await datasource.create(entry1);

          await datasource.create(entry2);

          await datasource.clear();

          final entries =
              await datasource.getAll();

          expect(
            entries.isEmpty,
            true,
          );
        },
      );
    },
  );
}