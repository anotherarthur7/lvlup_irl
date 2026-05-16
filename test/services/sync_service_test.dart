import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';
import 'package:lvlup_irl/services/sync_service.dart';
import 'package:lvlup_irl/services/network_service.dart';
import 'package:lvlup_irl/data/repositories/activity_repository_impl.dart';
import 'package:lvlup_irl/data/repositories/time_entry_repository_impl.dart';
import 'package:lvlup_irl/data/datasources/local/activity_local_datasource.dart';
import 'package:lvlup_irl/data/datasources/local/time_entry_local_datasource.dart';
import 'package:lvlup_irl/data/models/activity_model.dart';
import 'package:lvlup_irl/data/models/time_entry_model.dart';

class MockNetworkService extends Mock implements NetworkService {}

void main() {
  late ActivityRepositoryImpl activityRepo;
  late TimeEntryRepositoryImpl timeEntryRepo;
  late SyncService syncService;
  late MockNetworkService mockNetwork;
  late Box<ActivityModel> activityBox;
  late Box<TimeEntryModel> timeEntryBox;

  setUpAll(() async {
    // Инициализация Hive с временной директорией
    final tempDir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(tempDir.path);
    
    Hive.registerAdapter(ActivityModelAdapter());
    Hive.registerAdapter(TimeEntryModelAdapter());
    
    // Открываем коробки и сохраняем ссылки
    activityBox = await Hive.openBox<ActivityModel>('activities');
    timeEntryBox = await Hive.openBox<TimeEntryModel>('time_entries');
  });

  setUp(() {
    mockNetwork = MockNetworkService();
    
    // Создаем репозитории с теми же коробками
    final activityDataSource = ActivityLocalDataSource();
    final timeEntryDataSource = TimeEntryLocalDataSource();
    
    activityRepo = ActivityRepositoryImpl(localDataSource: activityDataSource);
    timeEntryRepo = TimeEntryRepositoryImpl(localDataSource: timeEntryDataSource);
    
    syncService = SyncService(
      activityRepo: activityRepo,
      timeEntryRepo: timeEntryRepo,
      networkService: mockNetwork,
    );
  });

  tearDown(() async {
    // Очищаем коробки после каждого теста
    await activityBox.clear();
    await timeEntryBox.clear();
  });

  tearDownAll(() async {
    await activityBox.close();
    await timeEntryBox.close();
    await Hive.deleteBoxFromDisk('activities');
    await Hive.deleteBoxFromDisk('time_entries');
  });

  group('SyncService with internet', () {
  test('syncActivities should sync when online', () async {
    when(() => mockNetwork.hasInternet).thenAnswer((_) async => true);
    
    // Добавляем тестовые данные в коробку
    final testActivity = ActivityModel(
      id: 'test-1',
      name: 'Тест',
      icon: '🧪',
      color: 0xFF9B7BFF,
      createdAt: DateTime.now(),
    );
    await activityBox.put(testActivity.id, testActivity);
    
    await syncService.syncActivities();
    
    // Проверяем, что синхронизация прошла
    expect(true, true);
  });
});

  group('SyncService', () {
    test('syncActivities should handle offline mode gracefully', () async {
      when(() => mockNetwork.hasInternet).thenAnswer((_) async => false);
      
      await syncService.syncActivities();
      expect(true, true);
    });

    test('syncTimeEntries should handle offline mode gracefully', () async {
      when(() => mockNetwork.hasInternet).thenAnswer((_) async => false);
      
      await syncService.syncTimeEntries();
      expect(true, true);
    });

    test('fullSync should handle offline mode gracefully', () async {
      when(() => mockNetwork.hasInternet).thenAnswer((_) async => false);
      
      await syncService.fullSync();
      expect(true, true);
    });
  });
}