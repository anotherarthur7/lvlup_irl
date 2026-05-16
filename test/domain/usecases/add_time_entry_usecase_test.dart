import 'package:flutter_test/flutter_test.dart';
import 'package:dartz/dartz.dart';
import 'package:mocktail/mocktail.dart';
import 'package:lvlup_irl/domain/entities/time_entry.dart';
import 'package:lvlup_irl/domain/repositories/time_entry_repository.dart';
import 'package:lvlup_irl/domain/usecases/time_entry/add_time_entry_usecase.dart';

class MockTimeEntryRepository extends Mock implements TimeEntryRepository {}

void main() {
  late AddTimeEntryUseCase useCase;
  late MockTimeEntryRepository mockRepository;

  setUp(() {
    mockRepository = MockTimeEntryRepository();
    useCase = AddTimeEntryUseCase(mockRepository);
  });

  final testEntry = TimeEntry(
    id: '1',
    activityId: 'activity-1',
    duration: 30,
    date: DateTime.now(),
    createdAt: DateTime.now(),
    updatedAt: null,
    note: null,
  );

  test('should add time entry successfully', () async {
    // Arrange
    when(() => mockRepository.addEntry(testEntry))
        .thenAnswer((_) async => Right(testEntry));

    // Act
    final result = await useCase(testEntry);

    // Assert
    result.fold(
      (failure) => fail('Should not return failure'),
      (entry) => expect(entry.id, '1'),
    );
    verify(() => mockRepository.addEntry(testEntry)).called(1);
  });
}