import 'package:equatable/equatable.dart';

class Activity extends Equatable {
  final String id;
  final String name;
  final String icon;
  final int color;
  final DateTime createdAt;
  final bool isActive;

  const Activity({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.createdAt,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [id, name, icon, color, createdAt, isActive];
}