// lib/presentation/blocs/theme/theme_cubit.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit()
      : super(_loadInitialTheme());

  static ThemeMode _loadInitialTheme() {
    final box =
        Hive.box<dynamic>(
      'app_settings',
    );

    final savedTheme =
        box.get('themeMode');

    switch (savedTheme) {
      case 'light':
        return ThemeMode.light;

      case 'dark':
        return ThemeMode.dark;

      default:
        return ThemeMode.system;
    }
  }

  Future<void> setTheme(
    ThemeMode mode,
  ) async {
    final box =
        Hive.box<dynamic>(
      'app_settings',
    );

    String value = 'system';

    switch (mode) {
      case ThemeMode.light:
        value = 'light';
        break;

      case ThemeMode.dark:
        value = 'dark';
        break;

      case ThemeMode.system:
        value = 'system';
        break;
    }

    await box.put(
      'themeMode',
      value,
    );

    emit(mode);
  }
}