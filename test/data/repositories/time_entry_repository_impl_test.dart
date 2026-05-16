import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:lvlup_irl/data/datasources/local/time_entry_local_datasource.dart';
import 'package:lvlup_irl/data/models/time_entry_model.dart';
import 'package:lvlup_irl/data/repositories/time_entry_repository_impl.dart';
import 'package:lvlup_irl/domain/entities/time_entry.dart';

class MockTimeEntryLocalDataSource extends Mock implements TimeEntryLocalDataSource {}

// Создаем фейковый класс для регистрации fallback value
class FakeTimeEntryModel extends Fake implements TimeEntryModel {}

void main() {
  late MockTimeEntryLocalDataSource mockDataSource;
  late TimeEntryRepositoryImpl repository;

  setUpAll(() {
    // Регистрируем fallback value для TimeEntryModel
    registerFallbackValue(FakeTimeEntryModel());
  });

  setUp(() {
    mockDataSource = MockTimeEntryLocalDataSource();
    repository = TimeEntryRepositoryImpl(localDataSource: mockDataSource);
  });

  test('addEntry creates and returns time entry', () async {
    final now = DateTime.now();
    
    final testModel = TimeEntryModel(
      id: '1',
      activityId: 'act-1',
      duration: 30,
      date: now,
      createdAt: now,
      updatedAt: null,
      note: null,
    );
    
    when(() => mockDataSource.create(any()))
        .thenAnswer((_) async => testModel);

    final entry = TimeEntry(
      id: '',
      activityId: 'act-1',
      duration: 30,
      date: now,
      createdAt: now,
      updatedAt: null,
      note: null,
    );

    final result = await repository.addEntry(entry);

    result.fold(
      (failure) => fail('Should not fail: $failure'),
      (resultEntry) {
        expect(resultEntry.activityId, 'act-1');
        expect(resultEntry.duration, 30);
      },
    );
    
    verify(() => mockDataSource.create(any())).called(1);
  });
}