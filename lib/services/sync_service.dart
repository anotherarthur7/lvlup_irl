// ============================================================================
// Файл: lib/services/sync_service.dart
// Назначение: Синхронизация данных между локальным Hive и облачным Supabase
// ============================================================================
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import 'network_service.dart';
import '../data/repositories/activity_repository_impl.dart';
import '../data/repositories/time_entry_repository_impl.dart';
import '../data/models/activity_model.dart';
import '../data/models/time_entry_model.dart';

/// Сервис синхронизации данных между локальным хранилищем (Hive) и облаком (Supabase)
/// При отсутствии интернета синхронизация не выполняется.
/// При наличии интернета и авторизованном пользователе:
/// - Локальные данные отправляются в облако
/// - Облачные данные загружаются и сохраняются локально
class SyncService {
  final SupabaseService _supabaseService;
  final NetworkService _networkService;
  final ActivityRepositoryImpl _activityRepo;
  final TimeEntryRepositoryImpl _timeEntryRepo;

  SyncService({
    required ActivityRepositoryImpl activityRepo,
    required TimeEntryRepositoryImpl timeEntryRepo,
    SupabaseService? supabaseService,
    NetworkService? networkService, 
  }) : _activityRepo = activityRepo,
       _timeEntryRepo = timeEntryRepo,
       _supabaseService = supabaseService ?? SupabaseService(),
       _networkService = networkService ?? NetworkService();

  SupabaseClient? get _client {
    try {
      return _supabaseService.client;
    } catch (e) {
      debugPrint('Supabase not initialized: $e');
      return null;
    }
  }

  Future<void> syncActivities() async {
    if (!await _networkService.hasInternet) return;

    final client = _client;
    if (client == null) return;

    final user = client.auth.currentUser;
    if (user == null) return;

    final localResult = await _activityRepo.getActivities();
    await localResult.fold(
      (failure) async => debugPrint('Sync: failed to get local activities'),
      (localActivities) async {
        for (final activity in localActivities) {
          // Теперь client не null, можно использовать !
          await client.from('activities').upsert(
            {
              'id': activity.id,
              'user_id': user.id,
              'name': activity.name,
              'icon': activity.icon,
              'color': activity.color,
              'created_at': activity.createdAt.toIso8601String(),
              'is_active': activity.isActive,
            },
            onConflict: 'id',
          );
        }

        final response = await client
            .from('activities')
            .select('*')
            .eq('user_id', user.id);

        for (final cloudActivity in response) {
          final exists = localActivities.any((a) => a.id == cloudActivity['id']);
          if (!exists) {
            final model = ActivityModel(
              id: cloudActivity['id'],
              name: cloudActivity['name'],
              icon: cloudActivity['icon'],
              color: cloudActivity['color'],
              createdAt: DateTime.parse(cloudActivity['created_at']),
              isActive: cloudActivity['is_active'] ?? true,
            );
            await _activityRepo.addActivity(model.toEntity());
          }
        }
      },
    );
  }

  Future<void> syncTimeEntries() async {
    if (!await _networkService.hasInternet) return;

    final client = _client;
    if (client == null) return;

    final user = client.auth.currentUser;
    if (user == null) return;

    final localResult = await _timeEntryRepo.getEntries();
    await localResult.fold(
      (failure) async => debugPrint('Sync: failed to get local entries'),
      (localEntries) async {
        for (final entry in localEntries) {
          await client.from('time_entries').upsert({
            'id': entry.id,
            'user_id': user.id,
            'activity_id': entry.activityId,
            'duration': entry.duration,
            'date': entry.date.toIso8601String().split('T')[0],
            'note': entry.note,
            'created_at': entry.createdAt.toIso8601String(),
          });
        }

        final response = await client
            .from('time_entries')
            .select('*')
            .eq('user_id', user.id);

        for (final cloudEntry in response) {
          final exists = localEntries.any((e) => e.id == cloudEntry['id']);
          if (!exists) {
            final model = TimeEntryModel(
              id: cloudEntry['id'],
              activityId: cloudEntry['activity_id'],
              duration: cloudEntry['duration'],
              date: DateTime.parse(cloudEntry['date']),
              note: cloudEntry['note'],
              createdAt: DateTime.parse(cloudEntry['created_at']),
              updatedAt: null,
            );
            await _timeEntryRepo.addEntry(model.toEntity());
          }
        }
      },
    );
  }

  Future<void> fullSync() async {
    await syncActivities();
    await syncTimeEntries();
  }
}