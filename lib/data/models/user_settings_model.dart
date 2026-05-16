import 'package:hive/hive.dart';

part 'user_settings_model.g.dart';

@HiveType(typeId: 2)
class UserSettingsModel {
  @HiveField(0)
  final String userName;
  
  @HiveField(1)
  final bool hasSeenOnboarding;

  UserSettingsModel({
    required this.userName,
    required this.hasSeenOnboarding,
  });
}