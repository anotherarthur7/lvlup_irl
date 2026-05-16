import 'package:equatable/equatable.dart';

class ProgressNote extends Equatable {
  final String id;

  final String activityId;

  final String text;

  final DateTime createdAt;

  const ProgressNote({
    required this.id,
    required this.activityId,
    required this.text,
    required this.createdAt,
  });

  @override
  List<Object> get props => [
        id,
        activityId,
        text,
        createdAt,
      ];
}