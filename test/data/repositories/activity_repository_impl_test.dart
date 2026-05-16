import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:lvlup_irl/data/datasources/local/activity_local_datasource.dart';
import 'package:lvlup_irl/data/models/activity_model.dart';
import 'package:lvlup_irl/data/repositories/activity_repository_impl.dart';

class MockActivityLocalDataSource extends Mock implements ActivityLocalDataSource {}

// Создаем фейковый класс для регистрации fallback value
class FakeActivityModel extends Fake implements ActivityModel {}

void main() {
  late MockActivityLocalDataSource mockDataSource;
  late ActivityRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(FakeActivityModel());
  });

  setUp(() {
    mockDataSource = MockActivityLocalDataSource();
    repository = ActivityRepositoryImpl(localDataSource: mockDataSource);
  });

  test('getActivities returns list of activities', () async {
    final now = DateTime.now();
    final testModels = [
      ActivityModel(
        id: '1',
        name: 'Английский',
        icon: '🇬🇧',
        color: 0xFF9B7BFF,
        createdAt: now,
      ),
    ];
    when(() => mockDataSource.getAll()).thenAnswer((_) async => testModels);

    final result = await repository.getActivities();

    result.fold(
      (failure) => fail('Should not return failure: $failure'),
      (activities) {
        expect(activities.length, 1);
        expect(activities[0].name, 'Английский');
      },
    );
  });

  test('getActivities returns error on failure', () async {
    when(() => mockDataSource.getAll()).thenThrow(Exception('DB error'));

    final result = await repository.getActivities();

    result.fold(
      (failure) => expect(failure.toString(), contains('DB error')),
      (_) => fail('Should return failure'),
    );
  });
}