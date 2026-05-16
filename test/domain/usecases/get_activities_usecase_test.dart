import 'package:flutter_test/flutter_test.dart';
import 'package:dartz/dartz.dart';
import 'package:mocktail/mocktail.dart';
import 'package:lvlup_irl/domain/entities/activity.dart';
import 'package:lvlup_irl/domain/repositories/activity_repository.dart';
import 'package:lvlup_irl/domain/usecases/activity/get_activities_usecase.dart';

class MockActivityRepository extends Mock implements ActivityRepository {}

void main() {
  late GetActivitiesUseCase useCase;
  late MockActivityRepository mockRepository;

  setUp(() {
    mockRepository = MockActivityRepository();
    useCase = GetActivitiesUseCase(mockRepository);
  });

  final testActivities = [
    Activity(
      id: '1',
      name: 'Английский',
      icon: '🇬🇧',
      color: 0xFF9B7BFF,
      createdAt: DateTime.now(),
    ),
  ];

  test('should get activities from repository', () async {
    // Arrange
    when(() => mockRepository.getActivities())
        .thenAnswer((_) async => Right(testActivities));

    // Act
    final result = await useCase();

    // Assert
    result.fold(
      (failure) => fail('Should not return failure'),
      (activities) => expect(activities.length, 1),
    );
    verify(() => mockRepository.getActivities()).called(1);
  });

  test('should return error when repository fails', () async {
    // Arrange
    when(() => mockRepository.getActivities())
        .thenAnswer((_) async => Left(Exception('Database error')));

    // Act
    final result = await useCase();

    // Assert
    result.fold(
      (failure) => expect(failure.toString(), contains('Database error')),
      (_) => fail('Should return failure'),
    );
  });
}