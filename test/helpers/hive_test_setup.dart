import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:lvlup_irl/data/models/activity_model.dart';
import 'package:lvlup_irl/data/models/time_entry_model.dart';
import 'package:lvlup_irl/data/models/user_settings_model.dart';

Future<void> initializeTestHive() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  final tempDir = await Directory.systemTemp.createTemp();

  Hive.init(tempDir.path);

  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(ActivityModelAdapter());
  }

  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(TimeEntryModelAdapter());
  }

  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(UserSettingsModelAdapter());
  }
}

Future<void> cleanTestHive() async {
  await Hive.deleteFromDisk();
}