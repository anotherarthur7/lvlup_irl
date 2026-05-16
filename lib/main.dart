// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/di/injection.dart';
import 'core/themes/app_theme.dart';

import 'presentation/blocs/dashboard/dashboard_bloc.dart';
import 'presentation/blocs/theme/theme_cubit.dart';

import 'presentation/pages/dashboard/dashboard_page.dart';
import 'presentation/pages/onboarding/onboarding_page.dart';

import 'presentation/pages/activity/add_activity_page.dart';
import 'presentation/pages/activity/manage_activities_page.dart';

import 'presentation/pages/stats/stats_page.dart';

import 'data/models/activity_model.dart';
import 'data/models/time_entry_model.dart';
import 'data/models/user_settings_model.dart';
import 'data/models/progress_note_model.dart';

import 'presentation/pages/progress/add_progress_note_page.dart';
import 'presentation/pages/progress/progress_notes_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // =========================================================================
    // HIVE
    // =========================================================================

    await Hive.initFlutter();

    // =========================================================================
    // REGISTER ADAPTERS
    // =========================================================================

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(
        ActivityModelAdapter(),
      );
    }

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(
        TimeEntryModelAdapter(),
      );
    }

    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(
        UserSettingsModelAdapter(),
      );
    }

    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(
        ProgressNoteModelAdapter(),
      );
    }

    // =========================================================================
    // OPEN BOXES
    // =========================================================================

    if (!Hive.isBoxOpen(
      'app_settings',
    )) {
      await Hive.openBox<dynamic>(
        'app_settings',
      );
    }

    if (!Hive.isBoxOpen(
      'activities',
    )) {
      await Hive.openBox<ActivityModel>(
        'activities',
      );
    }

    if (!Hive.isBoxOpen(
      'time_entries',
    )) {
      await Hive.openBox<TimeEntryModel>(
        'time_entries',
      );
    }

    if (!Hive.isBoxOpen(
      'progress_notes',
    )) {
      await Hive.openBox<ProgressNoteModel>(
        'progress_notes',
      );
    }

    // =========================================================================
    // DEPENDENCIES
    // =========================================================================

    await setupDependencies();
  } catch (e) {
    debugPrint(
      'Critical initialization error: $e',
    );

    runApp(
      ErrorApp(
        error:
            'Не удалось инициализировать приложение: $e',
      ),
    );

    return;
  }

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              getIt<DashboardBloc>()
                ..add(
                  const LoadDashboardEvent(),
                ),
        ),

        BlocProvider(
          create: (_) =>
              ThemeCubit(),
        ),
      ],
      child: const LVLUPIRLApp(),
    ),
  );
}

// ============================================================================
// ERROR APP
// ============================================================================

class ErrorApp
    extends StatelessWidget {
  final String error;

  const ErrorApp({
    super.key,
    required this.error,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding:
                const EdgeInsets.all(
              24,
            ),
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment
                      .center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Colors.red,
                ),

                const SizedBox(
                  height: 16,
                ),

                const Text(
                  'Ошибка инициализации',
                ),

                const SizedBox(
                  height: 8,
                ),

                Text(
                  error,
                  textAlign:
                      TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// ROOT APP
// ============================================================================

class LVLUPIRLApp
    extends StatelessWidget {
  const LVLUPIRLApp({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return BlocBuilder<
        ThemeCubit,
        ThemeMode>(
      builder: (
        context,
        themeMode,
      ) {
        return MaterialApp(
          title: 'LVLUP-IRL',

          debugShowCheckedModeBanner:
              false,

          theme:
              AppTheme.lightTheme,

          darkTheme:
              AppTheme.darkTheme,

          themeMode:
              themeMode,

          initialRoute: '/',

          routes: {
            '/': (context) =>
                const AuthCheck(),

            '/onboarding': (
              context,
            ) =>
                const OnboardingPage(),

            '/dashboard': (
              context,
            ) =>
                const DashboardPage(),

            '/add-activity': (
              context,
            ) =>
                const AddActivityPage(),

            '/manage-activities': (
              context,
            ) =>
                BlocProvider.value(
                  value:
                      context.read<
                          DashboardBloc>(),
                  child:
                      const ManageActivitiesPage(),
                ),

            '/stats': (
              context,
            ) =>
                const StatsPage(),

                '/add-progress-note': (
                  context,
                ) =>
                    const AddProgressNotePage(),

                '/progress-notes': (
                  context,
                ) =>
                    const ProgressNotesPage(),
          },
        );
      },
    );
  }
}

// ============================================================================
// APP ENTRY CHECK
// ============================================================================

class AuthCheck
    extends StatelessWidget {
  const AuthCheck({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final box =
        Hive.box<dynamic>(
      'app_settings',
    );

    final settings =
        box.get(
              'userSettings',
            )
            as UserSettingsModel?;

    final hasSeenOnboarding =
        settings
            ?.hasSeenOnboarding ??
        false;

    if (!hasSeenOnboarding) {
      return const OnboardingPage();
    }

    return const DashboardPage();
  }
}